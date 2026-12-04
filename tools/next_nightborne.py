#!/usr/bin/env python3
# Makes the Races - Nightborne theme's art (a BetterBags Next theme): Suramar by night, midnight indigo stone, slender gilded
# filigree, violet mana crystal, ley lines glowing faintly like veins, pale moonlight; and the siphon engine's art (the arcwine
# goblet, its wine, meniscus and glow; the ley line tracer's trail, head, flare and sigil; the stream of wine). See
# themes/next/Nightborne.lua for the research and what is this theme's own, and the "canvas geometry" block below for the
# numbers the engine reads from the theme's data. Lit from the top left, supersampled at the edges. Every random source is
# seeded: runs are byte-identical. Standard library only; the shared drawing helpers (PNG, height fields, checks) are
# tools/next_goblin.py's, copied. Run from the addon's root:
#   python3 tools/next_nightborne.py                 (everything, then the checks)
#   python3 tools/next_nightborne.py goblet wine     (only those)
#   PREV=<folder> python3 tools/next_nightborne.py goblet_big lines_big   (previews of the engine's art, not shipped)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Nightborne")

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


def norm3(x, y, z):
    ln = math.sqrt(x * x + y * y + z * z) or 1.0
    return x / ln, y / ln, z / ln


def dot_l(n):
    return n[0] * LIGHT[0] + n[1] * LIGHT[1] + n[2] * LIGHT[2]


def dot_h(n):
    return max(0.0, n[0] * HALF[0] + n[1] * HALF[1] + n[2] * HALF[2])


def poly(pts):
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    return (lambda x, y: sd_poly(x, y, pts)), (min(xs), min(ys), max(xs), max(ys))


def glow_paint(img, dist, box=None, core=0.9, halo=3.6, halo_a=0.5):
    """White light: dist(x, y) the distance to a stroke's middle line; a hot core (alpha 1) core either side of it, a soft
    halo round it (halo_a at the core, falling as a gaussian of halo). Takes the brighter of what is there."""
    x0, y0, x1, y1 = box or (0, 0, img.w, img.h)
    for y in range(max(0, y0), min(img.h, y1)):
        for x in range(max(0, x0), min(img.w, x1)):
            d = dist(x + 0.5, y + 0.5)
            if d > halo * 3.2:
                continue
            a = cover(d - core, 0.7)
            a = clamp(a + halo_a * math.exp(-(d / halo) ** 2) * (1 - a))
            i = y * img.w + x
            if a > img.a[i]:
                img.a[i] = a


def prof(stops, t):
    """A number along stops [(t, v), ...], straight between them."""
    t = clamp(t)
    for i in range(1, len(stops)):
        if t <= stops[i][0]:
            t0, v0 = stops[i - 1]
            t1, v1 = stops[i]
            return lerp(v0, v1, (t - t0) / (t1 - t0) if t1 > t0 else 0)
    return stops[-1][1]


def blur(vals, w, h, sigma, wrap=False):
    """A gaussian blur of a w x h field, separable; wrap: the field tiles both ways."""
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
                if wrap:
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
                if wrap:
                    yy %= h
                elif yy < 0 or yy >= h:
                    continue
                s += tmp[yy * w + x] * k[j + r]
            out[y * w + x] = s
    return out


# --- Fire -----------------------------------------------------------------------------------------------------------
# Fire as two fields over a canvas: coverage (C, a soft union of strokes) and heat (H, the hottest stroke at a pixel).
# A stroke is a polyline, its half width and heat functions of how far along it a pixel lies, its edge ragged by noise
# (a phase shifts the noise, so frames flicker). Rendered: heat through the fire ramp, the coolest parts the most
# translucent, a soft halo (the coverage blurred) round it all.
def sd_ellipse(x, y, cx, cy, rx, ry):
    """An ellipse's distance, near enough for coverage and bevels (exact on its axes)."""
    px, py = (x - cx) / rx, (y - cy) / ry
    k0 = math.hypot(px, py)
    k1 = math.hypot(px / rx, py / ry)
    return k0 * (k0 - 1) / k1 if k1 > 1e-9 else -min(rx, ry)


def polyline_dt(pts, x, y):
    """(distance to a polyline, how far along it the nearest point lies, 0..1)."""
    L = [0.0]
    for i in range(1, len(pts)):
        L.append(L[-1] + math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]))
    tot = L[-1] or 1.0
    best, bt = 1e9, 0.0
    for i in range(1, len(pts)):
        ax, ay = pts[i - 1]
        bx, by = pts[i]
        dx, dy = bx - ax, by - ay
        ll = dx * dx + dy * dy
        t = clamp(((x - ax) * dx + (y - ay) * dy) / ll) if ll > 1e-9 else 0.0
        e = math.hypot(x - ax - dx * t, y - ay - dy * t)
        if e < best:
            best, bt = e, (L[i - 1] + (L[i] - L[i - 1]) * t) / tot
    return best, bt


def lum(c):
    return 0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2]


def paint(img, pts, width, col, strength=0.85, rough=None, box=None):
    """War paint along a stroke: width(t) its half width along it, its edge roughened by rough(x, y) (pixels), laid over
    what is drawn keeping its shading (the paint's colour times the surface's light)."""
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    wm = max(width(k / 20) for k in range(21)) + 3
    x0, y0 = max(0, int(min(xs) - wm)), max(0, int(min(ys) - wm))
    x1, y1 = min(img.w, int(max(xs) + wm) + 1), min(img.h, int(max(ys) + wm) + 1)
    ref = lum(col)
    for y in range(y0, y1):
        for x in range(x0, x1):
            i = y * img.w + x
            if img.a[i] <= 0:
                continue
            X, Y = x + 0.5, y + 0.5
            d, t = polyline_dt(pts, X, Y)
            w = width(t) + (rough(X, Y) if rough else 0.0)
            a = strength * cover(d - w, 0.9)
            if a <= 0:
                continue
            k = clamp(lum((img.r[i], img.g[i], img.b[i])) / 0.2, 0.25, 1.0)
            c = tuple(clamp(v * k) for v in col)
            img.lighten(i, c, a)


# --- Metal, with a bump ---------------------------------------------------------------------------------------------
# Forged shapes here also take bump(x, y): a height added where the shape is, for the grain of timber and hammer marks.

class Forge(Metal):
    def shape(self, sdf, box, bevel=1.5, top=1.5, z=0.0, ridge=0.0, bump=None):
        x0, y0, x1, y1 = box
        self._add((x0 - 1.5, y0 - 1.5, x1 + 1.5, y1 + 1.5), 3, (sdf, bevel, top, z, ridge, bump))

    def field(self, x, y):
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
            elif kind == 1 or kind == 3:
                if kind == 1:
                    sdf, bevel, top, z, ridge = data
                    bump = None
                else:
                    sdf, bevel, top, z, ridge, bump = data
                dd = sdf(X, Y)
                if dd < 0:
                    b = clamp(-dd / bevel)
                    hh = z + top * math.sqrt(1 - (1 - b) ** 2) + ridge * max(0.0, -dd - bevel)
                    if bump is not None:
                        hh += bump(X, Y) * b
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

    def spike(self, tip, base, hw, z=0.0, ridge=0.55, bevel=0.6):
        """A forged spike from base (its middle) to tip, hw its half width at the base: two facets meeting on a ridge."""
        dx, dy = tip[0] - base[0], tip[1] - base[1]
        ln = math.hypot(dx, dy) or 1.0
        px, py = -dy / ln * hw, dx / ln * hw
        self.facets([(base[0] + px, base[1] + py), tip, (base[0] - px, base[1] - py),
                     (base[0] - dx / ln * hw * 0.6, base[1] - dy / ln * hw * 0.6)], bevel=bevel, top=0.6, z=z,
                    ridge=ridge)

def lancet_pts(cx, ybase, w, ys, R, n=22):
    """A pointed (two-centred) arch over a straight-sided opening: the base's left corner up the side to the spring line ys,
    two arcs of radius R meeting at the apex, down the other side. Returns the closed outline."""
    hw = w / 2
    th = math.acos((hw - R) / R)
    left, right = [], []
    for i in range(n + 1):
        a = math.pi - (math.pi - th) * i / n
        left.append((cx - hw + R + R * math.cos(a), ys - R * math.sin(a)))
    for i in range(n + 1):
        a = th + (math.pi - th) * i / n
        right.append((cx + hw - R - R * math.cos(a), ys - R * math.sin(a)))
    # right: from the apex (a = th) down to the side (a = pi)
    return [(cx - hw, ybase)] + left + right[1:] + [(cx + hw, ybase)]


def lancet_apex(w, ys, R):
    hw = w / 2
    return ys - math.sqrt(R * R - (R - hw) ** 2)


def spill(img, dist, col, strength, sigma):
    """Light of col spilling onto what is drawn near something that glows: dist(x, y) the distance to it."""
    for y in range(img.h):
        for x in range(img.w):
            i = y * img.w + x
            if img.a[i] <= 0:
                continue
            d = dist(x + 0.5, y + 0.5)
            if d > sigma * 3:
                continue
            g = strength * math.exp(-(max(d, 0) / sigma) ** 2)
            if g > 0.004:
                img.lighten(i, col, g)


def halo_over(img, dist, col, strength, sigma):
    """A soft glow laid under what is drawn, into clear pixels too."""
    for y in range(img.h):
        for x in range(img.w):
            d = dist(x + 0.5, y + 0.5)
            if d > sigma * 3:
                continue
            g = strength * math.exp(-(max(d, 0) / sigma) ** 2)
            if g <= 0.004:
                continue
            i = y * img.w + x
            a = img.a[i]
            if a >= 1:
                continue
            keep = (img.r[i], img.g[i], img.b[i])
            img.r[i], img.g[i], img.b[i], img.a[i] = col[0], col[1], col[2], g
            if a > 0:
                img.over(i, keep, a)


def shade_in(img, inside, amount, tint=None, tint_amount=0.0):
    """Darkens (and tints) what is drawn where inside(x, y) is a coverage 0..1."""
    for y in range(img.h):
        for x in range(img.w):
            i = y * img.w + x
            if img.a[i] <= 0:
                continue
            c = inside(x + 0.5, y + 0.5)
            if c <= 0:
                continue
            img.darken(i, amount * c)
            if tint:
                img.lighten(i, tint, tint_amount * c)




def sd_capsule(x, y, ax, ay, bx, by, ra, rb):
    """A tapering capsule: radius ra at a, rb at b."""
    px, py, dx, dy = x - ax, y - ay, bx - ax, by - ay
    ll = dx * dx + dy * dy
    t = clamp((px * dx + py * dy) / ll) if ll > 1e-9 else 0.0
    return math.hypot(px - dx * t, py - dy * t) - lerp(ra, rb, t)



# --- Paint, thong and wood helpers ----------------------------------------------------------------------------------

def tint_in(img, inside, col, strength=0.9, box=None, ref=0.25, floor=0.3):
    """Paint of col laid over what is drawn where inside(x, y) is a coverage 0..1, keeping the surface's shading."""
    x0, y0, x1, y1 = box or (0, 0, img.w, img.h)
    for y in range(max(0, int(y0)), min(img.h, int(y1) + 1)):
        for x in range(max(0, int(x0)), min(img.w, int(x1) + 1)):
            i = y * img.w + x
            if img.a[i] <= 0:
                continue
            c = inside(x + 0.5, y + 0.5)
            if c <= 0:
                continue
            k = clamp(lum((img.r[i], img.g[i], img.b[i])) / ref, floor, 1.3)
            img.lighten(i, (clamp(col[0] * k), clamp(col[1] * k), clamp(col[2] * k)), strength * c)


def rep(v, period):
    return v % period


def wood_tone(seed, w, h, sx=3.0, sy=16.0):
    """Timber grain on a ramp: long fibres running down. Repeats over w x h (sx and sy divide them)."""
    n = Noise(seed, max(1, int(w // sx)), max(1, int(h // sy)))
    m = Noise(seed + 1, max(1, int(w // (sx * 4))), max(1, int(h // (sy * 3))))

    def tone(x, y):
        return 0.1 * n.fbm(x / sx, y / sy, 3) + 0.07 * m.fbm(x / (sx * 4), y / (sy * 3), 2)

    def bump(x, y):
        return 0.5 * n.fbm(x / sx + 5, y / sy + 3, 3)

    return tone, bump


def thong_wrap(f, cx, hw, ytop, ybot, top, n, slant=2.0, w=1.05, step=4.0):
    """Leather thong wound round an upright pole (centre cx, half width hw) in n turns between ytop and ybot: each turn a
    slanting run of short bars, each lifted to ride the pole's round (its height is top * sqrt(1 - (dx / hw)^2))."""
    for k in range(n):
        y = ytop + (ybot - ytop) * (k + 0.5) / n
        pts = []
        x = cx - hw
        while x <= cx + hw + 0.01:
            pts.append((x, y + slant * (x - cx) / hw))
            x += step
        for i in range(len(pts) - 1):
            mx_ = (pts[i][0] + pts[i + 1][0]) / 2
            z = top * math.sqrt(max(0.0, 1 - ((mx_ - cx) / hw) ** 2)) + 0.25
            f.bar([pts[i], pts[i + 1]], w, w, z)


def thong_wrap_h(f, cy, hh, xleft, xright, top, n, slant=2.0, w=1.05, step=4.0):
    """The same round a pole lying along x (centre line y = cy, half height hh)."""
    for k in range(n):
        x = xleft + (xright - xleft) * (k + 0.5) / n
        pts = []
        y = cy - hh
        while y <= cy + hh + 0.01:
            pts.append((x + slant * (y - cy) / hh, y))
            y += step
        for i in range(len(pts) - 1):
            my = (pts[i][1] + pts[i + 1][1]) / 2
            z = top * math.sqrt(max(0.0, 1 - ((my - cy) / hh) ** 2)) + 0.25
            f.bar([pts[i], pts[i + 1]], w, w, z)


class Ctx:
    """One image drawn in canonical coordinates, optionally mirrored across its width (the outer side's drawing: shapes
    and paint are mirrored, the light is not)."""

    def __init__(self, w, h, flip=False):
        self.img = Image(w, h)
        self.w, self.h, self.flip = w, h, flip

    def mx(self, x):
        return self.w - x if self.flip else x

    def mp(self):
        return (lambda x, y: (self.w - x, y)) if self.flip else None

    def draw(self, f, material, tone=None, **kw):
        f.build(self.w, self.h)
        if tone is not None and self.flip:
            t0 = tone
            tone = lambda x, y: t0(self.w - x, y)
        f.draw(self.img, material, mapping=self.mp(), tone=tone, **kw)

    def tint(self, inside, col, strength=0.9, box=None, **kw):
        if self.flip:
            ins = lambda x, y: inside(self.w - x, y)
            if box:
                box = (self.w - box[2], box[1], self.w - box[0], box[3])
        else:
            ins = inside
        tint_in(self.img, ins, col, strength, box, **kw)


# --- A shape drawn as ONE coverage mask -----------------------------------------------------------------------------
# A sheet piece (the frog, the mask) is one signed distance (parts joined with a smooth minimum), so its silhouette is a
# single coverage with no inner outlines; light comes from a height built of the distance (rounded toward the rim) and
# of any carving added; colour is painted over it by position. sample(x, y) -> (distance, height, (r, g, b), shine).

def smin(a, b, k):
    h = clamp(0.5 + 0.5 * (b - a) / k)
    return b + (a - b) * h - k * h * (1 - h)


def sd_ell_rot(x, y, cx, cy, rx, ry, ang=0.0):
    c, s = math.cos(math.radians(ang)), math.sin(math.radians(ang))
    dx, dy = x - cx, y - cy
    return sd_ellipse(dx * c + dy * s + cx, -dx * s + dy * c + cy, cx, cy, rx, ry)


def local(x, y, cx, cy, ang):
    c, s = math.cos(math.radians(ang)), math.sin(math.radians(ang))
    dx, dy = x - cx, y - cy
    return dx * c + dy * s, -dx * s + dy * c


def shade_surface(img, ox, oy, w, h, sample, depth=1.0, gain=1.15, spec=0.35, gloss=26):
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
            cv = cover(D[n], 1.0)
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
            img.over((oy + j - 1) * img.w + (ox + i - 1), col, cv)


def down2(img):
    """The image at half its size, each pixel the mean of four (alpha weighted)."""
    w, h = img.w // 2, img.h // 2
    out = Image(w, h)
    for y in range(h):
        for x in range(w):
            ids = [(2 * y) * img.w + 2 * x, (2 * y) * img.w + 2 * x + 1, (2 * y + 1) * img.w + 2 * x,
                   (2 * y + 1) * img.w + 2 * x + 1]
            ta = sum(img.a[i] for i in ids)
            if ta <= 0:
                continue
            i = y * w + x
            out.r[i] = sum(img.r[k] * img.a[k] for k in ids) / ta
            out.g[i] = sum(img.g[k] * img.a[k] for k in ids) / ta
            out.b[i] = sum(img.b[k] * img.a[k] for k in ids) / ta
            out.a[i] = ta / 4
    return out


def sd_cap(x, y, seg):
    return sd_capsule(x, y, seg[0], seg[1], seg[2], seg[3], seg[4], seg[5])

# --- Helpers for the rest ---------------------------------------------------------------------------------------------

def resample(src, w, h, ss=4):
    """src scaled to w x h by area sampling (ss x ss taps a pixel), alpha weighted."""
    out = Image(w, h)
    kx, ky = src.w / w, src.h / h
    for y in range(h):
        for x in range(w):
            r = g = b = a = 0.0
            for j in range(ss):
                sy = min(src.h - 1, int((y + (j + 0.5) / ss) * ky))
                for i in range(ss):
                    sx = min(src.w - 1, int((x + (i + 0.5) / ss) * kx))
                    n = sy * src.w + sx
                    al = src.a[n]
                    r += src.r[n] * al
                    g += src.g[n] * al
                    b += src.b[n] * al
                    a += al
            if a > 0:
                n = y * w + x
                out.r[n], out.g[n], out.b[n], out.a[n] = r / a, g / a, b / a, a / (ss * ss)
    return out


def load(name):
    w, h, px = read_rgba(name)
    img = Image(w, h)
    for i, p in enumerate(px):
        img.r[i], img.g[i], img.b[i], img.a[i] = p[0] / 255, p[1] / 255, p[2] / 255, p[3] / 255
    return img


def paste(dst, src, ox, oy, glow_col=None):
    """src over dst at (ox, oy). glow_col: src is white light (its alpha), laid on as colour glow_col."""
    for y in range(src.h):
        for x in range(src.w):
            X, Y = ox + x, oy + y
            if 0 <= X < dst.w and 0 <= Y < dst.h:
                i = y * src.w + x
                if src.a[i] > 0:
                    col = glow_col or (src.r[i], src.g[i], src.b[i])
                    dst.over(Y * dst.w + X, col, src.a[i])

def check_white(name):
    w, h, px = read_rgba(name)
    worst = max(255 - min(p[0], p[1], p[2]) for p in px)
    ok = worst == 0
    print("  white %-16s darkest channel %d below white%s" % (name, worst, "" if ok else "  <-- FAILS"))
    return ok



# --- Materials ------------------------------------------------------------------------------------------------------
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55: pale gilded gold, a deeper old gold, violet mana
# crystal, midnight indigo stone, moon silver, crimson enamel (for danger).

BODY_MEAN = (0.09, 0.07, 0.15)
GOLD = [(0.0, (0.15, 0.08, 0.03)), (0.3, (0.44, 0.29, 0.1)), (0.55, (0.8, 0.62, 0.3)), (0.8, (0.98, 0.86, 0.54)),
        (1.0, (1.0, 0.97, 0.84))]
GOLDD = [(0.0, (0.1, 0.05, 0.02)), (0.3, (0.32, 0.2, 0.07)), (0.55, (0.62, 0.46, 0.2)), (0.8, (0.86, 0.72, 0.42)),
         (1.0, (0.98, 0.92, 0.72))]
VIOLET = [(0.0, (0.07, 0.02, 0.15)), (0.3, (0.27, 0.09, 0.48)), (0.55, (0.55, 0.3, 0.88)), (0.8, (0.8, 0.62, 1.0)),
          (1.0, (0.97, 0.93, 1.0))]
INDIGO = [(0.0, (0.015, 0.01, 0.04)), (0.3, (0.05, 0.035, 0.1)), (0.55, (0.11, 0.08, 0.2)), (0.8, (0.2, 0.16, 0.34)),
          (1.0, (0.38, 0.34, 0.55))]
SILVER = [(0.0, (0.08, 0.07, 0.12)), (0.3, (0.3, 0.28, 0.4)), (0.55, (0.62, 0.6, 0.74)), (0.8, (0.86, 0.85, 0.96)),
          (1.0, (1.0, 1.0, 1.0))]
CRIMSON = [(0.0, (0.1, 0.01, 0.03)), (0.3, (0.36, 0.04, 0.09)), (0.55, (0.66, 0.1, 0.18)), (0.8, (0.88, 0.3, 0.38)),
           (1.0, (1.0, 0.75, 0.78))]
SHADE = (0.01, 0.008, 0.03)
VIOLET_C = (0.62, 0.36, 0.95)
ARCANE_C = (0.82, 0.58, 1.0)
LEY_C = (0.55, 0.78, 1.0)
GOLD_C = (0.95, 0.8, 0.45)
MOON_C = (0.92, 0.9, 1.0)
WINE_C = (0.85, 0.35, 0.95)


def rect_in(x, y, x0, y0, x1, y1, r=0.4):
    return cover(sd_box(x, y, (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2, (y1 - y0) / 2, min(r, (x1 - x0) / 2)), 0.8)


def ell_pts(cx, cy, rx, ry, a0=0.0, a1=360.0, n=96):
    return [(cx + rx * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cy + ry * math.sin(math.radians(a0 + (a1 - a0) * i / n)))
            for i in range(n + 1)]


def spiral_pts(cx, cy, r0, r1, a0, turns, n=40, ry=1.0):
    """A spiral from radius r0 at angle a0 (degrees) winding turns times (negative: the other way) to r1."""
    out = []
    for i in range(n + 1):
        t = i / n
        a = math.radians(a0 + 360.0 * turns * t)
        r = lerp(r0, r1, t)
        out.append((cx + r * math.cos(a), cy + r * ry * math.sin(a)))
    return out


def mirror_x(pts, cx):
    return [(2 * cx - x, y) for x, y in pts]


def field_light(img, fn, box=None):
    """White light: fn(x, y) gives an alpha; takes the brighter of what is there."""
    x0, y0, x1, y1 = box or (0, 0, img.w, img.h)
    for y in range(max(0, int(y0)), min(img.h, int(y1))):
        for x in range(max(0, int(x0)), min(img.w, int(x1))):
            a = fn(x + 0.5, y + 0.5)
            i = y * img.w + x
            if a > img.a[i]:
                img.a[i] = clamp(a)


# --- The emblem (crest.png, sigil.png) -----------------------------------------------------------------------------
# This theme's own emblem, not the Nightborne crest: a crescent moon (its horns up) cradling a lily bud, in a slender gold
# ring. On a 128 canvas, centre (64, 64). EMBLEM_* give the shapes both pieces are made of: the crest drawn as gold and
# violet enamel, the sigil as a glowing line drawing of the same outlines.

def crescent_d(x, y, cx=64.0, cy=70.0, R=30.0, r=25.5, off=(0.0, -9.5)):
    """The crescent: a disc less a disc moved up, so its horns point up round the bud."""
    return max(math.hypot(x - cx, y - cy) - R, -(math.hypot(x - cx - off[0], y - cy - off[1]) - r))


def bud_petals():
    """The lily bud standing in the crescent's cradle: a tall pointed middle petal (base y 76, tip y 24) and two side
    petals flaring out and up, their tips curled outward. Closed outlines, on the 128 canvas."""
    cx = 64.0
    mid_l, mid_r = [], []
    for i in range(31):
        t = i / 30
        y = lerp(76.0, 24.0, t)
        w = 10.5 * math.sin(math.pi * (0.08 + 0.92 * t)) ** 0.75 * (1 - 0.25 * t)
        mid_l.append((cx - w, y))
        mid_r.append((cx + w, y))
    mid = mid_l + mid_r[::-1]
    side = []
    for sgn in (-1, 1):
        outer = bezier((cx + sgn * 3.0, 77.0), (cx + sgn * 20.0, 72.0), (cx + sgn * 25.0, 52.0), (cx + sgn * 24.0, 38.0), 18)
        tip = [(cx + sgn * 24.0, 38.0), (cx + sgn * 27.5, 33.5)]
        inner = bezier((cx + sgn * 27.5, 33.5), (cx + sgn * 18.0, 40.0), (cx + sgn * 13.0, 56.0), (cx + sgn * 6.0, 70.0), 18)
        side.append(outer + tip[1:] + inner[1:])
    return [mid] + side


def bud_d(x, y):
    return min(sd_poly(x, y, pts) for pts in bud_petals())


def bud_lines():
    """The bud's outlines as strokes (for the sigil), and the middle petal's vein."""
    out = [pts + pts[:1] for pts in bud_petals()]
    out.append([(64.0, 70.0), (64.0, 36.0)])
    return out


def crescent_lines():
    cx, cy, R, r, oy = 64.0, 70.0, 30.0, 25.5, -9.5
    # the outer arc below the horns and the inner arc, meeting at the horns
    outer, inner = [], []
    # the horns: where the circles cross
    u = (R * R - r * r + oy * oy) / (2 * oy)
    xh = math.sqrt(max(0.0, R * R - u * u))
    # the outer arc from the left horn down round the bottom to the right horn (y down: angles fall through 90)
    a0 = math.degrees(math.atan2(u, -xh)) % 360.0
    a1 = math.degrees(math.atan2(u, xh))
    for i in range(49):
        a = math.radians(lerp(a0, a1, i / 48))
        outer.append((cx + R * math.cos(a), cy + R * math.sin(a)))
    ui = u - oy
    b0 = math.degrees(math.atan2(ui, -xh)) % 360.0
    b1 = math.degrees(math.atan2(ui, xh))
    for i in range(49):
        a = math.radians(lerp(b0, b1, i / 48))
        inner.append((cx + r * math.cos(a), cy + oy + r * math.sin(a)))
    return [outer, inner]


# --- The goblet (goblet.png, wine.png, meniscus.png, goblet_glow.png) --------------------------------------------------
# Canvas geometry, shared with the engine (shares of each canvas, x from the left, y from the top; the theme's data):
#   goblet.png 128 x 256: Mouth = {0.16, 0.08, 0.84} (the rim, x 20.5 to 107.5 at y 20.5), Bowl = {0.10, 0.46} (the bowl's
#   inside, y 25.6 to 117.8), Foot = 0.96 (the foot's bottom, x 30.7 to 97.3 at y 245.8). wine.png the same canvas: the
#   arcwine from y 0.12 (30.7) down to 0.46, even in colour top to bottom (the engine crops it by texture coordinates from
#   the bottom up to its level), drawn UNDER the goblet: the bowl is violet glass you see it through. meniscus.png 128 x 16:
#   a thin bright ellipse (white, ADD), centre y 8, across x 4 to 124 (the engine sizes it to the bowl at the level).
#   goblet_glow.png the same canvas: the goblet's glow alone (white, ADD).
# Drawn at twice the size (G2 below) and halved.

MOUTH = (0.16, 0.08, 0.84)
BOWL = (0.10, 0.46)
FOOT = 0.96
WINE_TOP = 0.12
GW, GH = 128, 256
K2 = 2.0
CXg = GW * K2 / 2                      # 128 at twice the size
RIM_Y = MOUTH[1] * GH * K2             # 40.96
RIM_RX = (MOUTH[2] - MOUTH[0]) / 2 * GW * K2   # 87.04
RIM_RY = 7.0
IN_TOP = BOWL[0] * GH * K2             # 51.2
IN_BOT = BOWL[1] * GH * K2             # 235.52
OUT_BOT = IN_BOT + 8.0
WALL = 4.8
FOOT_Y = FOOT * GH * K2                # 491.52
FOOT_RX = 0.26 * GW * K2               # 66.56
FOOT_RY = 8.5


def _bowl_hw(y, top, bot, w):
    t = clamp((y - top) / (bot - top))
    base = w * (1 - t ** 3.4) ** 0.42
    return base * (1 - 0.055 * math.exp(-((t - 0.14) / 0.11) ** 2) + 0.03 * math.exp(-((t - 0.5) / 0.2) ** 2))


def hw_in(y):
    return _bowl_hw(y, RIM_Y, IN_BOT, RIM_RX - WALL)


def hw_out(y):
    return _bowl_hw(y, RIM_Y, OUT_BOT, RIM_RX)


def profile_poly(hw, top, bot, n=80):
    left, right = [], []
    for i in range(n + 1):
        y = lerp(top, bot, (i / n) ** 0.85)
        w = hw(y)
        left.append((CXg - w, y))
        right.append((CXg + w, y))
    return left + right[::-1]


OUTER_PTS = ell_pts(CXg, RIM_Y, RIM_RX, RIM_RY, 180.0, 360.0, 48)[:-1] + profile_poly(hw_out, RIM_Y, OUT_BOT)[::-1]
WINE_PTS = profile_poly(hw_in, WINE_TOP * GH * K2, IN_BOT)


def goblet_outer_d(x, y):
    return sd_poly(x, y, OUTER_PTS)


def calyx_top(x):
    """The calyx's petals: pointed, tips at y 196 on the middle and every 36 across, dipping to 230 between."""
    p = abs(((x - CXg) / 36.0 + 0.5) % 1.0 - 0.5) * 2.0
    return 200.0 + 32.0 * p ** 0.6 + 0.003 * (x - CXg) ** 2


def calyx_d(x, y):
    return max(calyx_top(x) - y, abs(x - CXg) - hw_out(y) - 1.8, y - 250.0)


def knot_pts():
    cy = 334.0
    return [(CXg, cy - 30.0), (CXg + 15.0, cy - 15.0), (CXg + 15.0, cy + 13.0), (CXg, cy + 28.0), (CXg - 15.0, cy + 13.0),
            (CXg - 15.0, cy - 15.0)]


def foot_flare(y):
    t = clamp((y - 436.0) / (FOOT_Y - FOOT_RY - 436.0))
    return 5.5 + (FOOT_RX - 9.0) * t ** 2.4


def foot_d(x, y):
    cone = max(abs(x - CXg) - foot_flare(y), 436.0 - y, y - (FOOT_Y - FOOT_RY))
    disc = sd_ellipse(x, y, CXg, FOOT_Y - FOOT_RY, FOOT_RX, FOOT_RY)
    return smin(cone, disc, 2.0)


def glass_layer(img):
    """The bowl's violet crystal: faint in its middle so the wine shows through, denser toward its silhouette (looking
    through more glass), lit from the top left: a bright streak down its left, a soft glint on its right, the rim's back."""
    x0, y0, x1, y1 = CXg - RIM_RX - 2, RIM_Y - RIM_RY - 2, CXg + RIM_RX + 2, OUT_BOT + 2
    for y in range(int(y0), int(y1) + 1):
        for x in range(int(x0), int(x1) + 1):
            X, Y = x + 0.5, y + 0.5
            d = goblet_outer_d(X, Y)
            cv = cover(d, 1.0)
            if cv <= 0:
                continue
            inside = max(0.0, -d)
            hw = max(1.0, hw_out(max(Y, RIM_Y)))
            u = (X - CXg) / hw            # -1 left .. 1 right
            edge = math.exp(-(inside / 6.0) ** 2)
            a = 0.13 + 0.5 * edge + 0.1 * smoothstep(0.55, 1.0, abs(u))
            col = mix((0.36, 0.2, 0.66), (0.66, 0.48, 0.98), clamp(0.5 - 0.5 * u))
            # the streak of light down the left of the bowl
            sx = math.exp(-((u + 0.62) / 0.07) ** 2) * smoothstep(RIM_Y + 6, RIM_Y + 30, Y) * (1 - smoothstep(150.0, 205.0, Y))
            sx2 = 0.5 * math.exp(-((u + 0.46) / 0.025) ** 2) * smoothstep(RIM_Y + 14, RIM_Y + 40, Y) * (1 - smoothstep(110.0, 160.0, Y))
            gl = 0.5 * math.exp(-((u - 0.74) / 0.06) ** 2) * math.exp(-((Y - 120.0) / 38.0) ** 2)
            hi = clamp(sx * 0.75 + sx2 + gl)
            col = mix(col, (0.97, 0.94, 1.0), clamp(hi * 1.1))
            a = clamp(a + hi * 0.6)
            # the inside of the mouth: the back wall seen over the rim, a touch lighter
            if Y < RIM_Y + RIM_RY and sd_ellipse(X, Y, CXg, RIM_Y, RIM_RX - WALL, RIM_RY - 1.6) < 0:
                a = max(a, 0.22)
                col = mix(col, (0.74, 0.6, 1.0), 0.4)
            img.over(y * img.w + x, col, a * cv)


def goblet_art(scale=K2):
    W, H = int(GW * scale), int(GH * scale)
    img = Image(W, H)
    glass_layer(img)
    # the calyx: gold petals cupping the bowl's foot
    cx = Forge()
    cx.shape(calyx_d, (CXg - 92, 188, CXg + 92, 252), bevel=3.0, top=2.2, z=1.0,
             bump=lambda x, y: 1.6 * (1 - abs(((x - CXg) / 36.0 + 0.5) % 1.0 - 0.5) * 2.0) ** 2)
    # the stem, collars and foot
    cx.bar([(CXg, 244.0), (CXg, 452.0)], 4.8, 5.6, 0.0)
    for (cy, rx, ry, z) in ((252.0, 15.0, 4.6, 2.0), (262.0, 9.0, 3.2, 2.0), (298.0, 8.5, 3.0, 2.0), (370.0, 8.5, 3.0, 2.0),
                            (430.0, 10.0, 3.4, 2.0)):
        cx.shape(lambda x, y, cy=cy, rx=rx, ry=ry: sd_ellipse(x, y, CXg, cy, rx, ry), (CXg - rx, cy - ry, CXg + rx, cy + ry),
                 bevel=2.4, top=2.6, z=z)
    cx.shape(foot_d, (CXg - FOOT_RX - 2, 434.0, CXg + FOOT_RX + 2, FOOT_Y + 1), bevel=4.0, top=3.0, z=0.0)
    cx.build(W, H)
    cx.draw(img, GOLD, shade=0.0, spec=0.9, gloss=30, gain=1.25)
    # a fine engraved vein up each petal, and a line along the calyx's foot
    def vein(x, y):
        p = abs(((x - CXg) / 36.0 + 0.5) % 1.0 - 0.5) * 2.0 * 36.0
        on = cover(p - 0.7, 0.7) * smoothstep(calyx_top(x) + 3.0, calyx_top(x) + 8.0, y) * (1 - smoothstep(236.0, 242.0, y))
        return on * (1.0 if calyx_d(x, y) < -2.0 else 0.0)
    shade_in(img, vein, 0.55)
    # the prongs holding the knot
    pr = Forge()
    for sgn in (-1, 1):
        pr.bar(bezier((CXg + sgn * 5.0, 300.0), (CXg + sgn * 16.0, 304.0), (CXg + sgn * 19.0, 318.0), (CXg + sgn * 16.0, 330.0), 14),
               2.0, 1.4, 3.0)
        pr.bar(bezier((CXg + sgn * 5.0, 368.0), (CXg + sgn * 16.0, 364.0), (CXg + sgn * 19.0, 352.0), (CXg + sgn * 16.0, 340.0), 14),
               2.0, 1.4, 3.0)
    pr.build(W, H)
    pr.draw(img, GOLD, shade=0.4, offset=(0.8, 1.2), blur=0.8, spec=0.9, gloss=30)
    # the crystal knot
    kn = Forge()
    kn.facets(knot_pts(), bevel=1.2, top=0.8, z=4.0, ridge=0.5)
    kn.build(W, H)
    kn.draw(img, VIOLET, shade=0.45, offset=(1.0, 1.5), blur=1.0, spec=1.0, gloss=40, gain=1.3, depth=1.2)
    glow_at(img, CXg - 6.0, 318.0, 3.0, 0.75, (1.0, 0.97, 1.0), cut=8.0)
    # filigree: scrolls rising from the petal tips up the bowl, ending in curls; a jewel over the middle petal
    fl = Forge()
    for sgn in (-1, 1):
        tipx = CXg + sgn * 36.0
        s1 = bezier((tipx, 198.0), (tipx + sgn * 6.0, 176.0), (tipx + sgn * 22.0, 168.0), (tipx + sgn * 28.0, 150.0), 20)
        c1 = spiral_pts(tipx + sgn * 21.0, 146.0, 7.5, 2.0, 0.0 if sgn > 0 else 180.0, -1.25 * sgn, 30)
        fl.bar(s1, 1.9, 1.5, 1.0)
        fl.bar(c1, 1.5, 1.2, 1.0)
        s2 = bezier((tipx - sgn * 4.0, 205.0), (tipx - sgn * 12.0, 186.0), (tipx - sgn * 8.0, 168.0), (tipx - sgn * 14.0, 156.0), 16)
        fl.bar(s2, 1.5, 1.1, 1.0)
        fl.bar(spiral_pts(tipx - sgn * 19.0, 158.0, 5.0, 1.5, 0.0 if sgn < 0 else 180.0, 1.2 * sgn, 24), 1.2, 1.0, 1.0)
        tip2 = CXg + sgn * 72.0
        s3 = bezier((tip2, 200.0), (tip2 + sgn * 2.0, 178.0), (tip2 - sgn * 4.0, 160.0), (tip2 - sgn * 10.0, 146.0), 16)
        fl.bar(s3, 1.6, 1.1, 1.0)
        fl.bar(spiral_pts(tip2 - sgn * 4.0, 142.0, 6.0, 1.5, 180.0 if sgn > 0 else 0.0, 1.2 * sgn, 24), 1.2, 1.0, 1.0)
    fl.bar([(CXg, 198.0), (CXg, 182.0)], 1.8, 1.4, 1.0)
    for sgn in (-1, 1):
        fl.bar(bezier((CXg, 186.0), (CXg + sgn * 10.0, 186.0), (CXg + sgn * 12.0, 172.0), (CXg + sgn * 5.0, 168.0), 14), 1.3, 1.0, 1.0)
    # a beaded band of gold under the rim, on the front of the bowl
    for i in range(29):
        a = math.radians(14.0 + 152.0 * i / 28)
        bx, by = CXg + (RIM_RX - 4.0) * math.cos(a), RIM_Y + 15.0 + 7.0 * math.sin(a)
        fl.dome(bx, by, 1.7, 0.6)
    fl.build(W, H)
    fl.draw(img, GOLD, shade=0.35, offset=(0.8, 1.2), blur=0.8, spec=0.95, gloss=30, gain=1.2)
    # the jewels: one over the middle petal, three on the foot
    jw = Forge()
    jw.facets([(CXg, 168.0), (CXg + 6.5, 175.0), (CXg, 183.0), (CXg - 6.5, 175.0)], bevel=1.0, top=0.7, z=4.0, ridge=0.5)
    for (jx, jy, jr) in ((CXg, 476.0, 5.0), (CXg - 34.0, 478.0, 3.4), (CXg + 34.0, 478.0, 3.4)):
        jw.dome(jx, jy, jr, 3.0)
    jw.build(W, H)
    jw.draw(img, VIOLET, shade=0.45, offset=(0.6, 0.9), blur=0.6, spec=1.0, gloss=40, gain=1.3)
    # the rim: a slender gold ring round the mouth
    rm = Forge()
    rm.bar(ell_pts(CXg, RIM_Y, RIM_RX - 1.6, RIM_RY, 180.0, 360.0, 60), 1.9, 1.9, 0.0)
    rm.bar(ell_pts(CXg, RIM_Y, RIM_RX - 1.6, RIM_RY, 0.0, 180.0, 60), 2.8, 2.8, 1.0)
    rm.build(W, H)
    rm.draw(img, GOLD, shade=0.3, offset=(0.6, 1.0), blur=0.7, spec=0.95, gloss=30, gain=1.25)
    return img


def goblet():
    return down2(goblet_art()).save("goblet.png")


def wine():
    """The arcwine, filling the bowl's inside from y 0.12 to 0.46: even top to bottom; across it, luminous in the middle,
    deeper toward the glass, a soft band of light on its left."""
    W, H = int(GW * K2), int(GH * K2)
    img = Image(W, H)
    top = WINE_TOP * GH * K2
    for y in range(int(top) - 1, int(IN_BOT) + 2):
        for x in range(W):
            X, Y = x + 0.5, y + 0.5
            d = max(sd_poly(X, Y, WINE_PTS), top - Y)
            cv = cover(d + 1.2, 1.0)
            if cv <= 0:
                continue
            u = (X - CXg) / (RIM_RX - WALL)
            k = clamp(1 - abs(u + 0.12) ** 1.6)
            col = ramp([(0.0, (0.3, 0.05, 0.46)), (0.45, (0.66, 0.2, 0.84)), (0.8, (0.9, 0.42, 0.98)), (1.0, (0.99, 0.66, 1.0))],
                       k ** 0.85)
            col = mix(col, (1.0, 0.86, 1.0), 0.32 * math.exp(-((u + 0.4) / 0.1) ** 2))
            img.over(y * W + x, col, cv * 0.97)
    return down2(img).save("wine.png")


def meniscus():
    w, h = 128, 16
    img = white(w, h)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            d = sd_ellipse(X, Y, 64.0, 8.0, 59.0, 4.2)
            front = 0.6 + 0.4 * smoothstep(7.0, 11.0, Y)
            a = front * (cover(abs(d) - 0.6, 0.8) + 0.45 * math.exp(-(d / 1.8) ** 2)) + 0.2 * cover(d, 1.0)
            # brighter toward the left, where the light falls
            a *= 0.75 + 0.25 * (1 - X / w)
            img.a[y * w + x] = clamp(a) * (1 - smoothstep(122.0, 126.0, abs(X - 64.0) + 64.0)) * \
                (1 - smoothstep(14.5, 16.0, Y)) * smoothstep(0.0, 1.5, Y)
    return img.save("meniscus.png")


def goblet_glow():
    g = load("goblet.png")
    w, h = g.w, g.h
    a = [clamp(v * 1.5) for v in g.a]
    b1 = blur(a, w, h, 5.0)
    b2 = blur(a, w, h, 12.0)
    img = white(w, h)
    for y in range(h):
        for x in range(w):
            i = y * w + x
            bowl = 1.0 - 0.45 * smoothstep(OUT_BOT / K2 - 12, OUT_BOT / K2 + 30, y)
            v = (0.9 * b1[i] + 0.8 * b2[i]) * bowl
            edge = min(x, w - 1 - x, y, h - 1 - y)
            img.a[i] = clamp(v) * smoothstep(0.0, 6.0, edge)
    return img.save("goblet_glow.png")


# --- The tracer (trail.png, head.png, flare.png, sigil.png, stream.png) ----------------------------------------------------

def trail():
    """256 x 32 white: a soft glowing beam, bright at its right end (the head) fading to nothing at its left; a hot thin
    core and a soft halo across it, clear in its top and bottom rows."""
    w, h = 256, 32
    img = white(w, h)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            t = X / w
            along = t ** 1.6 * (1 - smoothstep(0.985, 1.0, t) * 0.0)
            d = abs(Y - 16.0)
            core = cover(d - 1.1, 0.9) * (0.4 + 0.6 * t ** 0.8)
            halo = 0.5 * math.exp(-(d / 3.6) ** 2) + 0.18 * math.exp(-(d / 8.0) ** 2)
            a = clamp(core + halo) * along
            img.a[y * w + x] = a * (1 - smoothstep(12.0, 15.5, d))
    return img.save("trail.png")


def head():
    """64 white: a bright soft four-point star."""
    s = 64
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5 - 32, y + 0.5 - 32
            d = math.hypot(X, Y)
            st = math.exp(-(abs(X) * abs(Y)) / 5.0) * math.exp(-(d / 22.0) ** 2)
            dg = 0.35 * math.exp(-(abs(X + Y) * abs(X - Y)) / 8.0) * math.exp(-(d / 10.0) ** 2)
            a = st + dg + math.exp(-(d / 3.2) ** 2) + 0.35 * math.exp(-(d / 9.0) ** 2)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(27.0, 31.0, d))
    return img.save("head.png")


def flare():
    """128 white: a soft burst, a hot core and bloom, sixteen thin rays of different lengths, clear at its edges."""
    s = 128
    img = white(s, s)
    rng = random.Random(91101)
    rays = [(k * 360.0 / 16 + rng.uniform(-4, 4), rng.uniform(0.45, 1.0) * (1.0 if k % 4 == 0 else 0.7)) for k in range(16)]
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5 - 64, y + 0.5 - 64
            d = math.hypot(X, Y)
            ang = math.degrees(math.atan2(Y, X))
            r = 0.0
            for (ra, ln) in rays:
                da = ((ang - ra + 180.0) % 360.0) - 180.0
                across = abs(math.radians(da)) * d
                r = max(r, math.exp(-(across / 0.9) ** 2) * math.exp(-(d / (56.0 * ln)) ** 2) * ln)
            v = math.exp(-(d / 7.0) ** 2) + 0.45 * math.exp(-(d / 20.0) ** 2) + 0.15 * math.exp(-(d / 38.0) ** 2) + 0.8 * r
            img.a[y * s + x] = clamp(v) * (1 - smoothstep(56.0, 62.0, d))
    return img.save("flare.png")


def sigil():
    """128 white: the emblem's crescent and lily as a glowing line drawing (for ADD)."""
    s = 128
    img = white(s, s)
    ln = Lines(margin=14.0)
    for pts in crescent_lines() + bud_lines():
        ln.add(pts)
    # the ring round it, broken at the top under the bud's tip
    ln.add(ell_pts(64.0, 64.0, 54.0, 54.0, -70.0, 250.0, 120))
    ln.build(s, s)
    glow_paint(img, ln.dist, core=0.85, halo=3.4, halo_a=0.5)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 64, y + 0.5 - 64)
            img.a[y * s + x] *= 1 - smoothstep(59.0, 63.0, d)
    return img.save("sigil.png")


def stream():
    """32 x 128 white: a soft ribbon of glowing liquid running down, seamless top to bottom: a bright core wavering a
    little across, threads of light along it, soft edges."""
    w, h = 32, 128
    img = white(w, h)
    n1 = Noise(91201, 4, 8)
    n2 = Noise(91202, 8, 16)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            wob = 1.2 * n1.fbm(0.5, Y / 16.0, 2)
            d = abs(X - 16.0 - wob)
            width = 6.0 + 1.2 * n1.fbm(2.5, Y / 16.0 + 3, 2)
            body = 1 - smoothstep(width * 0.45, width, d)
            threads = 0.3 * clamp(n2.fbm(X / 4.0, Y / 8.0, 2) * 2.0)
            a = body * (0.7 + threads) + 0.35 * math.exp(-(d / 2.2) ** 2) + 0.2 * math.exp(-(d / 9.0) ** 2)
            img.a[y * w + x] = clamp(a) * (1 - smoothstep(13.0, 15.5, abs(X - 16.0)))
    return img.save("stream.png")


# --- Body (body.png) ------------------------------------------------------------------------------------------------
# 256 x 256, opaque, tiled both ways: midnight-indigo stone, silk-smooth (a broad soft cloud, a fine grain barely there),
# carved with a very faint ogee lattice of arcane filigree (128 across, 64 down; a pin of light where its lines cross) and
# crossed by a few faint ley veins (periodic over the tile, a pale blue-violet light along them, a branch or two); rescaled
# to BODY_MEAN, so items read over it.

def ogee_d(x, y, P=128.0, R=64.0, A=13.0):
    """Distance to the nearest line of an ogee lattice: two families of waves, y = A sin(2 pi x / P) and its mirror, every R
    down. Repeats over P x R."""
    best = 99.0
    for sgn in (1.0, -1.0):
        s = sgn * A * math.sin(TAU * x / P)
        slope = sgn * A * TAU / P * math.cos(TAU * x / P)
        f = (y - s) % R
        d = min(f, R - f) / math.sqrt(1 + slope * slope)
        best = min(best, d)
    return best


def vein_paths():
    """Ley veins, each periodic over the tile: two running down (x a sum of sines of y), one across, short branches."""
    out = []
    for (x0, a1, p1, a2, p2) in ((70.0, 18.0, 0.4, 7.0, 2.1), (190.0, 14.0, 2.6, 9.0, 0.7)):
        out.append([(x0 + a1 * math.sin(TAU * y / 256 + p1) + a2 * math.sin(3 * TAU * y / 256 + p2), y)
                    for y in [k * 4.0 for k in range(65)]])
    out.append([(x, 150.0 + 16.0 * math.sin(TAU * x / 256 + 1.3) + 6.0 * math.sin(2 * TAU * x / 256 + 0.2))
                for x in [k * 4.0 for k in range(65)]])
    # branches: short curves off the veins
    for (bx, by, ex, ey, cx_, cy_) in ((86.0, 40.0, 118.0, 20.0, 104.0, 40.0), (176.0, 96.0, 140.0, 80.0, 158.0, 98.0),
                                       (76.0, 196.0, 40.0, 214.0, 58.0, 196.0), (206.0, 220.0, 236.0, 240.0, 224.0, 222.0)):
        out.append(bezier((bx, by), (cx_, cy_), (cx_, cy_), (ex, ey), 12))
    return out


def body():
    s = 256
    broad = Noise(91301, 4, 4)
    soft = Noise(91302, 16, 16)
    grain = Noise(91303, 64, 64)
    ln = Lines(margin=12.0)
    for pts in vein_paths():
        ln.add_tiled(pts, 256, 256)
    ln.build(s, s)
    H = [0.0] * (s * s)
    T = [0.0] * (s * s)
    V = [0.0] * (s * s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            d = ogee_d(X, Y)
            # the lattice carved in fine: a narrow groove with a hair of a raised lip
            z = -0.28 * math.exp(-(d / 0.8) ** 2) + 0.08 * math.exp(-((d - 1.6) / 0.8) ** 2)
            z += 0.05 * grain.fbm(X / 4, Y / 4, 2)
            H[y * s + x] = z
            nodes = 0.0
            for nx_ in (0.0, 64.0, 128.0, 192.0, 256.0):
                for ny_ in (0.0, 64.0, 128.0, 192.0, 256.0):
                    r = math.hypot(X - nx_, Y - ny_)
                    if r < 6:
                        nodes = max(nodes, math.exp(-(r / 1.5) ** 2))
            T[y * s + x] = 0.06 * broad.fbm(X / 64, Y / 64, 2) + 0.035 * soft.fbm(X / 16, Y / 16, 3) + 0.05 * nodes \
                + 0.025 * math.exp(-(d / 1.0) ** 2)
            dv = ln.dist(X, Y)
            V[y * s + x] = 0.55 * cover(dv - 0.45, 0.8) + 0.28 * math.exp(-(dv / 2.6) ** 2) + 0.1 * math.exp(-(dv / 8.0) ** 2)
    base = []
    for y in range(s):
        for x in range(s):
            gx = (H[y * s + (x + 1) % s] - H[y * s + (x - 1) % s]) * 0.5
            gy = (H[((y + 1) % s) * s + x] - H[((y - 1) % s) * s + x]) * 0.5
            n = norm3(-gx * 1.2, -gy * 1.2, 1.0)
            t = 0.55 + (dot_l(n) - LIGHT[2]) * 0.7 + T[y * s + x]
            col = ramp(INDIGO, t)
            sp = 0.03 * dot_h(n) ** 20
            col = (col[0] + sp, col[1] + sp, col[2] + sp * 1.2)
            v = V[y * s + x]
            col = (col[0] + 0.1 * v * 0.62, col[1] + 0.1 * v * 0.7, col[2] + 0.1 * v * 1.1)
            base.append(col)
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / (s * s))
        chans[c][:] = [b[c] * k for b in base]
    return img.save("body.png")


# --- The frame (frame.png, frame_outer.png, ley_side.png, ley_side_outer.png) ----------------------------------------------
# frame.png 64 x 256, tiled down every 256, straddling the bag's inner edge (the file's middle): a slender gilded rail (two
# fine gold bars, x 12 and 28, on a narrow strip of indigo stone) with a thin channel of violet mana crystal between them
# (x 16.5 to 23.5, centre 20, faceted), held every 64 by a small gold clasp (a crescent with a bead); on the body's side
# a fine gold tendril curling down (a scroll every 128). frame_outer.png the outer side's own drawing (shapes mirrored,
# the light not). ley_side.png the channel's light alone (white, soft, the same canvas), for ADD: the ley line breathing;
# ley_side_outer.png the same for frame_outer.png (its channel at x 44).

LEY_X = 20.0


def frame_art(right):
    w, h = 64, 256
    c = Ctx(w, h, right)
    gn = Noise(91401, 16, 64)
    st = Forge()
    st.shape(lambda x, y: sd_box(x, y, 20.0, 128.0, 10.5, 400.0), (9, -80, 31, 336), bevel=1.6, top=1.0,
             bump=lambda x, y: 0.12 * gn.fbm(x / 3, y / 3, 2))
    st.tile(None, 256)
    c.draw(st, INDIGO, tone=lambda x, y: 0.12 + 0.04 * gn.fbm(x / 6, y / 12, 2), shade=0.6, offset=(1.2, 1.6), blur=1.0,
           spec=0.3, gloss=26, gain=1.1)
    # the crystal channel: long facets, a ridge down its middle
    cr = Forge()
    cr.shape(lambda x, y: sd_box(x, y, LEY_X, 128.0, 3.6, 400.0), (16, -80, 24, 336), bevel=1.2, top=0.6, z=1.0, ridge=0.55)
    cr.tile(None, 256)
    c.draw(cr, VIOLET, shade=0.3, offset=(0.5, 0.8), blur=0.5, spec=1.0, gloss=40, gain=1.3, depth=1.2,
           tone=lambda x, y: 0.06 * gn.fbm(x / 2, y / 10 + 5, 2) - 0.04)
    # the gold bars
    gb = Forge()
    for bx in (12.0, 28.0):
        gb.bar([(bx, -20.0), (bx, 276.0)], 2.3, 2.3, 1.0)
    gb.tile(None, 256)
    c.draw(gb, GOLD, shade=0.55, offset=(1.0, 1.4), blur=0.8, spec=0.9, gloss=30, gain=1.25)
    # clasps every 64: a small crescent over the channel with a bead
    cl = Forge()
    for k in range(-1, 6):
        cy = 32.0 + 64.0 * k
        cl.shape(lambda x, y, cy=cy: crescent_d(x, y, LEY_X, cy + 1.0, 7.0, 6.0, (0.0, -2.8)), (12, cy - 8, 28, cy + 9),
                 bevel=1.2, top=1.6, z=3.0)
        cl.dome(LEY_X, cy - 1.0, 1.9, 3.4)
    cl.tile(None, 256)
    c.draw(cl, GOLD, shade=0.55, offset=(0.8, 1.2), blur=0.7, spec=0.95, gloss=30, gain=1.25)
    # the tendril on the body's side: a thread of gold waving down, a curl every 128
    td = Forge()
    pts = [(40.5 + 2.6 * math.sin(TAU * y / 128.0), y) for y in [k * 2.0 - 20.0 for k in range(149)]]
    td.bar(pts, 1.15, 1.15, 0.5)
    for k in range(-1, 4):
        cy = 64.0 + 128.0 * k
        td.bar(bezier((40.5, cy - 4.0), (46.0, cy - 6.0), (50.0, cy), (48.5, cy + 5.0), 12), 1.05, 0.9, 0.5)
        td.bar(spiral_pts(46.0, cy + 5.0, 2.6, 0.6, 0.0, 0.9, 18), 0.95, 0.8, 0.5)
        td.dome(51.5, cy - 7.0, 1.3, 1.0)
    td.tile(None, 256)
    c.draw(td, GOLD, shade=0.5, offset=(0.8, 1.1), blur=0.6, spec=0.9, gloss=30, gain=1.2)
    return c.img


def frame():
    frame_art(False).save("frame.png")
    return frame_art(True).save("frame_outer.png")


def ley_art(cx):
    w, h = 64, 256
    img = white(w, h)
    for y in range(h):
        for x in range(w):
            d = abs(x + 0.5 - cx)
            a = 0.85 * cover(d - 2.6, 0.9) + 0.45 * math.exp(-(d / 4.5) ** 2) + 0.16 * math.exp(-(d / 10.0) ** 2)
            img.a[y * w + x] = clamp(a) * (1 - smoothstep(17.0, 20.5, d))
    return img


def ley_side():
    ley_art(LEY_X).save("ley_side.png")
    return ley_art(64.0 - LEY_X).save("ley_side_outer.png")


# --- Top, gems and base (top.png, gems.png, base.png) ---------------------------------------------------------------------
# top.png 256 x 64, tiled across: an openwork gold arcade along the bag's top: a fine rail at y 5 and a stronger one at
# y 31, between them a pointed (ogee) arch every 64 (springing from the lower rail at x 64k, its apex at y 9 under a
# small crescent moon), a slender spire at each junction rising to a violet orb at y 5, a little cut violet gem under each
# arch (x 32 + 64k, y 23), a fringe of fine scallops under the rail; clear below y 44. gems.png the gems' and orbs' light
# alone (white, for ADD). base.png 256 x 32: a slender gold rail with a fine scroll running along it on a thin band of
# indigo stone, a violet bead every 64.

ARCH = 64.0
ARCH_OFF = 16.0
TOP_GEMS = [(ARCH_OFF + 32.0 + ARCH * k, 23.0) for k in range(4)]
TOP_ORBS = [(ARCH_OFF + ARCH * k, 7.0) for k in range(4)]


def arch_pts(x0):
    """An ogee arch from (x0, 31) to (x0 + 64, 31), its apex at (x0 + 32, 9)."""
    left = bezier((x0 + 1.0, 31.0), (x0 + 3.0, 20.0), (x0 + 22.0, 22.0), (x0 + 32.0, 9.0), 20)
    right = bezier((x0 + 32.0, 9.0), (x0 + 42.0, 22.0), (x0 + 61.0, 20.0), (x0 + 63.0, 31.0), 20)
    return left + right[1:]


def top():
    w, h = 256, 64
    c = Ctx(w, h)
    g = Forge()
    g.bar([(-10.0, 31.0), (266.0, 31.0)], 2.4, 2.4, 1.0)
    g.bar([(-10.0, 4.5), (266.0, 4.5)], 1.3, 1.3, 0.5)
    for k in range(-1, 5):
        x0 = ARCH_OFF + ARCH * k
        g.bar(arch_pts(x0), 1.5, 1.5, 1.4)
        # an inner arch, finer, inside the first
        inner = bezier((x0 + 9.0, 31.0), (x0 + 11.0, 25.0), (x0 + 24.0, 25.0), (x0 + 32.0, 16.0), 16) + \
            bezier((x0 + 32.0, 16.0), (x0 + 40.0, 25.0), (x0 + 53.0, 25.0), (x0 + 55.0, 31.0), 16)[1:]
        g.bar(inner, 0.95, 0.95, 1.0)
        # the spire at the junction
        g.bar([(x0, 31.0), (x0, 10.0)], 1.5, 0.9, 1.6)
        # the crescent over the apex
        g.shape(lambda x, y, x0=x0: crescent_d(x, y, x0 + 32.0, 6.5, 4.6, 3.9, (0.0, -1.9)), (x0 + 26, 0, x0 + 38, 12),
                bevel=0.9, top=1.2, z=1.6)
        # scallops under the rail
        for j in range(4):
            sx = x0 + 8.0 + 16.0 * j
            g.bar(ell_pts(sx, 33.5, 7.2, 5.5, 10.0, 170.0, 16), 0.85, 0.85, 0.8)
            g.dome(sx, 39.6, 1.15, 0.9)
    g.tile(256)
    c.draw(g, GOLD, shade=0.6, offset=(1.0, 1.5), blur=0.9, spec=0.9, gloss=30, gain=1.25)
    gm = Forge()
    for k in range(-1, 5):
        gx = ARCH_OFF + 32.0 + ARCH * k
        gm.facets([(gx, 18.0), (gx + 4.2, 23.0), (gx, 29.0), (gx - 4.2, 23.0)], bevel=0.8, top=0.6, z=2.0, ridge=0.5)
        gm.dome(ARCH_OFF + ARCH * k, 7.0, 2.6, 2.4)
    gm.tile(256)
    c.draw(gm, VIOLET, shade=0.45, offset=(0.6, 0.9), blur=0.6, spec=1.0, gloss=40, gain=1.3)
    return c.img.save("top.png")


def gems():
    w, h = 256, 64
    img = white(w, h)
    lights = [(gx + sx, gy, 1.0) for (gx, gy) in TOP_GEMS for sx in (-256.0, 0.0, 256.0)] + \
        [(ox + sx, oy, 0.85) for (ox, oy) in TOP_ORBS for sx in (-256.0, 0.0, 256.0)]
    for y in range(h):
        for x in range(w):
            a = 0.0
            for (lx, ly, k) in lights:
                if abs(x + 0.5 - lx) > 16:
                    continue
                d = math.hypot(x + 0.5 - lx, y + 0.5 - ly)
                a = max(a, k * (cover(d - 2.4, 0.9) * 0.9 + 0.42 * math.exp(-(d / 4.2) ** 2) + 0.14 * math.exp(-(d / 9.0) ** 2)))
            img.a[y * w + x] = clamp(a) * (1 - smoothstep(40.0, 46.0, y + 0.5)) * smoothstep(0.0, 3.0, y + 0.5)
    return img.save("gems.png")


def base():
    w, h = 256, 32
    c = Ctx(w, h)
    gn = Noise(91501, 64, 8)
    st = Forge()
    st.shape(lambda x, y: sd_box(x, y, 128.0, 16.0, 400.0, 7.0), (-80, 9, 336, 23), bevel=1.6, top=1.0,
             bump=lambda x, y: 0.12 * gn.fbm(x / 3, y / 3, 2))
    st.tile(256)
    c.draw(st, INDIGO, shade=0.55, offset=(1.0, 1.5), blur=0.9, spec=0.3, gloss=26, tone=lambda x, y: 0.12)
    g = Forge()
    g.bar([(-10.0, 8.0), (266.0, 8.0)], 1.7, 1.7, 1.0)
    g.bar([(-10.0, 24.5), (266.0, 24.5)], 2.1, 2.1, 1.0)
    # a running scroll: a wave with a curl in each hollow
    wave = [(x, 16.0 + 4.0 * math.sin(TAU * x / 64.0)) for x in [k * 2.0 - 20.0 for k in range(149)]]
    g.bar(wave, 0.95, 0.95, 1.2)
    for k in range(-1, 5):
        cx0 = 64.0 * k
        g.bar(spiral_pts(cx0 + 16.0 + 4.0, 16.0 + 1.0, 3.6, 0.8, 200.0, 0.9, 20), 0.85, 0.7, 1.2)
        g.bar(spiral_pts(cx0 + 48.0 - 4.0, 16.0 - 1.0, 3.6, 0.8, 20.0, 0.9, 20), 0.85, 0.7, 1.2)
    g.tile(256)
    c.draw(g, GOLD, shade=0.5, offset=(0.7, 1.1), blur=0.7, spec=0.9, gloss=30, gain=1.25)
    gm = Forge()
    for k in range(-1, 5):
        gm.dome(64.0 * k, 16.0, 2.4, 2.0)
    gm.tile(256)
    c.draw(gm, VIOLET, shade=0.4, offset=(0.5, 0.8), blur=0.5, spec=1.0, gloss=40, gain=1.3)
    return c.img.save("base.png")


# --- Corners (corner_tl/tr/bl/br.png) ------------------------------------------------------------------------------------
# 64 x 64: a SOLID jewel (the file's 10 to 54 square fully opaque): a plate of midnight enamel in a bevelled gold frame,
# a gold filigree knot over it, a small violet crystal at its heart; each its own knot: a quatrefoil of loops (top left),
# a crescent over interlaced rings (top right), a four-petalled lily (bottom left), an eight-pointed star of loops (bottom
# right). Drawn for the top left and mirrored for each corner (shapes, not light).

CORNER_LO, CORNER_HI = 10.0, 54.0


def corners():
    s, cc, hw = 64, 32.0, (CORNER_HI - CORNER_LO) / 2
    for idx, (name, sx, sy) in enumerate((("corner_tl.png", -1, -1), ("corner_tr.png", 1, -1), ("corner_bl.png", -1, 1),
                                          ("corner_br.png", 1, 1))):
        seed = 91601 + idx * 7
        flipx, flipy = sx > 0, sy > 0

        def mp(x, y, flipx=flipx, flipy=flipy):
            return (s - x if flipx else x), (s - y if flipy else y)

        img = Image(s, s)
        gn = Noise(seed, 16, 16)
        fr = Forge()
        fr.shape(lambda x, y: sd_box(x, y, cc, cc, hw, hw, 2.5), (CORNER_LO, CORNER_LO, CORNER_HI, CORNER_HI), bevel=3.2,
                 top=2.0)
        fr.build(s, s)
        fr.draw(img, GOLD, shade=0.65, offset=(1.3, 1.8), blur=1.1, spec=0.9, gloss=30, gain=1.2, mapping=mp)
        pl = Forge()
        pl.shape(lambda x, y: sd_box(x, y, cc, cc, hw - 4.0, hw - 4.0, 4.0), (CORNER_LO + 4, CORNER_LO + 4, CORNER_HI - 4,
                                                                               CORNER_HI - 4), bevel=1.2, top=0.6, z=2.0,
                 bump=lambda x, y: 0.15 * gn.fbm(x / 3, y / 3, 2))
        pl.build(s, s)
        pl.draw(img, INDIGO, shade=0.5, offset=(0.8, 1.1), blur=0.7, spec=0.4, gloss=30, gain=1.1,
                tone=lambda x, y: 0.1 + 0.05 * gn.fbm(x / 8, y / 8, 2), mapping=mp)
        k = Forge()
        if idx == 0:
            for a in (45.0, 135.0, 225.0, 315.0):
                ox, oy = cc + 8.5 * math.cos(math.radians(a)), cc + 8.5 * math.sin(math.radians(a))
                k.bar(ell_pts(ox, oy, 6.2, 6.2, 0.0, 360.0, 40), 1.25, 1.25, 3.0)
        elif idx == 1:
            k.shape(lambda x, y: crescent_d(x, y, cc, cc + 3.0, 13.0, 11.0, (0.0, -4.0)), (cc - 14, cc - 12, cc + 14, cc + 17),
                    bevel=1.4, top=2.0, z=3.0)
            for sgn in (-1, 1):
                k.bar(bezier((cc + sgn * 12.5, cc - 5.0), (cc + sgn * 17.0, cc - 9.0), (cc + sgn * 17.0, cc - 15.0),
                             (cc + sgn * 12.0, cc - 15.0), 14), 1.05, 0.9, 3.4)
                k.dome(cc + sgn * 12.0, cc - 12.5, 1.3, 3.6)
        elif idx == 2:
            for a in (0.0, 90.0, 180.0, 270.0):
                k.shape(lambda x, y, a=a: sd_ell_rot(x, y, cc + 10.0 * math.cos(math.radians(a)), cc + 10.0 * math.sin(math.radians(a)),
                                                      9.5, 4.2, a), (cc - 21, cc - 21, cc + 21, cc + 21), bevel=1.6, top=1.8, z=3.0,
                        ridge=0.3)
        else:
            for j in range(8):
                a = j * 45.0
                tipx, tipy = cc + 17.0 * math.cos(math.radians(a)), cc + 17.0 * math.sin(math.radians(a))
                lx, ly = cc + 7.0 * math.cos(math.radians(a - 22.5)), cc + 7.0 * math.sin(math.radians(a - 22.5))
                rx_, ry_ = cc + 7.0 * math.cos(math.radians(a + 22.5)), cc + 7.0 * math.sin(math.radians(a + 22.5))
                k.bar([(lx, ly), (tipx, tipy), (rx_, ry_)], 1.05, 1.05, 3.0)
        k.bar(ell_pts(cc, cc, 6.4, 6.4, 0.0, 360.0, 40), 1.3, 1.3, 3.6)
        k.build(s, s)
        k.draw(img, GOLD, shade=0.55, offset=(0.8, 1.2), blur=0.7, spec=0.95, gloss=30, gain=1.25, mapping=mp)
        gm = Forge()
        gm.facets([(cc, cc - 5.0), (cc + 4.6, cc), (cc, cc + 5.0), (cc - 4.6, cc)], bevel=0.9, top=0.7, z=5.0, ridge=0.55)
        gm.build(s, s)
        gm.draw(img, VIOLET, shade=0.45, offset=(0.6, 0.9), blur=0.5, spec=1.0, gloss=40, gain=1.3, mapping=mp)
        glow_at(img, cc - 1.5, cc - 2.0, 1.2, 0.7, (1.0, 0.97, 1.0), cut=3.0)
        img.save(name)


# --- Emblem and glow (crest.png, glow.png) --------------------------------------------------------------------------
# crest.png 128 x 128: the theme's own emblem: a gold crescent moon (horns up) cradling a lily bud in violet enamel, its
# petals edged in gold, on a disc of midnight enamel sown with three tiny stars, in a slender gold ring (58 across the
# middle, centre (64, 64)) beaded at the four quarters.

def crest():
    s = 128
    cx, cy = 64.0, 64.0
    img = Image(s, s)
    rg = Forge()
    rg.shape(lambda x, y: abs(math.hypot(x - cx, y - cy) - 56.0) - 3.2, (2, 2, 126, 126), bevel=1.6, top=1.8, z=1.0)
    for a in (0.0, 90.0, 180.0, 270.0):
        rg.dome(cx + 56.0 * math.cos(math.radians(a)), cy + 56.0 * math.sin(math.radians(a)), 3.4, 2.0)
    rg.build(s, s)
    rg.draw(img, GOLD, shade=0.65, offset=(1.4, 2.0), blur=1.3, spec=0.9, gloss=30, gain=1.2)
    dn = Forge()
    dn.shape(lambda x, y: math.hypot(x - cx, y - cy) - 52.6, (10, 10, 118, 118), bevel=1.2, top=0.8, z=0.5)
    dn.build(s, s)
    dn.draw(img, INDIGO, shade=0.0, spec=0.35, gloss=30, gain=1.0,
            tone=lambda x, y: 0.02 + 0.12 * (1 - math.hypot(x - cx + 14, y - cy + 16) / 70.0))
    for (sx_, sy_, r) in ((34.0, 34.0, 1.5), (95.0, 30.0, 1.2), (99.0, 50.0, 0.9), (28.0, 52.0, 0.9)):
        glow_at(img, sx_, sy_, r, 0.9, (0.9, 0.86, 1.0), cut=r * 3.5)
    # the crescent in gold
    cr = Forge()
    cr.shape(lambda x, y: crescent_d(x, y), (30, 36, 98, 104), bevel=4.0, top=3.0, z=2.0)
    cr.build(s, s)
    cr.draw(img, GOLD, shade=0.6, offset=(1.2, 1.7), blur=1.0, spec=0.95, gloss=32, gain=1.25)
    # the bud: gold petals (their edges), violet enamel inside them
    bd = Forge()
    for pts in bud_petals():
        sdf, box = poly(pts)
        bd.shape(sdf, box, bevel=2.0, top=2.0, z=4.0)
    bd.build(s, s)
    bd.draw(img, GOLD, shade=0.6, offset=(1.0, 1.4), blur=0.9, spec=0.95, gloss=30, gain=1.25)
    en = Forge()
    for pts in bud_petals():
        sdf, box = poly(pts)
        en.shape(lambda x, y, sdf=sdf: sdf(x, y) + 1.7, box, bevel=2.6, top=1.4, z=5.0, ridge=0.08)
    en.build(s, s)
    en.draw(img, VIOLET, shade=0.0, spec=0.95, gloss=36, gain=1.3, tone=lambda x, y: 0.02 - 0.1 * (y - 50.0) / 30.0)
    # the middle petal's vein
    shade_in(img, lambda x, y: cover(abs(x - 64.0) - 0.5, 0.6) * smoothstep(34.0, 40.0, y) * (1 - smoothstep(66.0, 70.0, y)),
             0.35, (1.0, 0.9, 0.6), 0.6)
    glow_at(img, 58.0, 34.0, 1.8, 0.7, (1.0, 0.98, 1.0), cut=5.0)
    return img.save("crest.png")


def glow():
    s = 128
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 64, y + 0.5 - 64)
            img.a[y * s + x] = math.exp(-(d / 24.0) ** 2) * (1 - smoothstep(50.0, 62.0, d))
    return img.save("glow.png")


# --- The arcane lamppost (lamp.png, lamp_glow.png) ------------------------------------------------------------------------
# lamp.png 64 x 256: a slender Suramar lamppost standing on the floor (its plinth's foot at y 252): a stepped plinth of
# indigo stone banded in gold, a tall fluted gold post with collars and filigree scrolls near its foot and head, and at its
# top a gold crescent (horns up) cradling a violet orb of mana (centre (32, 40), radius 11), a fine spire over it.
# lamp_glow.png the orb's light alone (white, for ADD).

ORB = (32.0, 40.0, 11.0)


def lamp():
    w, h = 64, 256
    img = Image(w, h)
    pl = Forge()
    pl.shape(lambda x, y: sd_box(x, y, 32.0, 244.0, 15.0, 8.0, 1.5), (17, 236, 47, 252), bevel=2.0, top=1.6)
    pl.shape(lambda x, y: sd_box(x, y, 32.0, 232.0, 10.5, 5.0, 1.5), (21, 227, 43, 237), bevel=1.8, top=1.6, z=1.4)
    pl.build(w, h)
    pl.draw(img, INDIGO, shade=0.6, offset=(1.2, 1.6), blur=1.0, spec=0.4, gloss=26, gain=1.2, tone=lambda x, y: 0.16)
    g = Forge()
    g.shape(lambda x, y: sd_box(x, y, 32.0, 237.0, 15.5, 1.3, 0.8), (16, 235, 48, 239), bevel=1.0, top=1.2, z=2.0)
    g.shape(lambda x, y: sd_box(x, y, 32.0, 226.5, 11.0, 1.3, 0.8), (20, 224, 44, 229), bevel=1.0, top=1.2, z=2.0)
    g.bar([(32.0, 226.0), (32.0, 62.0)], 2.8, 2.2, 0.0)
    for (cy, rx) in ((220.0, 5.5), (200.0, 4.2), (110.0, 3.8), (66.0, 5.2)):
        g.shape(lambda x, y, cy=cy, rx=rx: sd_ellipse(x, y, 32.0, cy, rx, 2.0), (32 - rx, cy - 2, 32 + rx, cy + 2), bevel=1.4,
                top=1.6, z=1.4)
    for sgn in (-1, 1):
        g.bar(bezier((32.0, 214.0), (32.0 + sgn * 8.0, 210.0), (32.0 + sgn * 10.0, 200.0), (32.0 + sgn * 5.0, 194.0), 14), 1.1, 0.8,
              1.0)
        g.bar(spiral_pts(32.0 + sgn * 4.0, 197.0, 2.6, 0.6, 0.0 if sgn > 0 else 180.0, -0.9 * sgn, 16), 0.85, 0.7, 1.0)
        g.bar(bezier((32.0, 104.0), (32.0 + sgn * 9.0, 100.0), (32.0 + sgn * 10.0, 86.0), (32.0 + sgn * 4.0, 78.0), 14), 1.1, 0.8,
              1.0)
        g.bar(spiral_pts(32.0 + sgn * 4.5, 81.0, 2.8, 0.6, 0.0 if sgn > 0 else 180.0, -0.9 * sgn, 16), 0.85, 0.7, 1.0)
    # the crescent cradling the orb, and the spire over it
    g.shape(lambda x, y: crescent_d(x, y, ORB[0], ORB[1] + 4.0, 16.5, 14.5, (0.0, -5.0)), (14, 24, 50, 62), bevel=1.6, top=2.0,
            z=1.0)
    g.bar([(32.0, 27.0), (32.0, 9.0)], 1.3, 0.6, 1.0)
    g.dome(32.0, 18.0, 1.8, 1.4)
    g.build(w, h)
    g.draw(img, GOLD, shade=0.55, offset=(1.0, 1.4), blur=0.9, spec=0.9, gloss=30, gain=1.25)
    ob = Forge()
    ob.dome(ORB[0], ORB[1], ORB[2], 2.0)
    ob.build(w, h)
    ob.draw(img, VIOLET, shade=0.3, offset=(0.6, 0.9), blur=0.6, spec=0.8, gloss=30, gain=1.1, tone=lambda x, y: 0.1)
    lighten_in(img, ORB[0] + 1.0, ORB[1] + 1.0, 5.0, 0.6, (0.95, 0.85, 1.0), cut=10.0)
    glow_at(img, ORB[0] - 4.0, ORB[1] - 4.5, 1.8, 0.85, (1.0, 1.0, 1.0), cut=4.5)
    return img.save("lamp.png")


def lamp_glow():
    w, h = 64, 256
    img = white(w, h)
    for y in range(0, 96):
        for x in range(w):
            d = math.hypot(x + 0.5 - ORB[0], y + 0.5 - ORB[1])
            a = 0.85 * cover(d - ORB[2] + 1.0, 1.2) + 0.5 * math.exp(-(d / 13.0) ** 2) + 0.2 * math.exp(-(d / 22.0) ** 2)
            img.a[y * w + x] = clamp(a) * (1 - smoothstep(26.0, 31.0, d))
    return img.save("lamp_glow.png")


# --- Mana crystals (crystals.png, crystals_glow.png) -----------------------------------------------------------------------
# crystals.png 64 x 64: a floating cluster of violet mana crystals, five long six-sided points of different lengths and
# tilts springing from one root (about (32, 46)), a gold band round the root; crystals_glow.png their light (white, ADD).

CRYSTALS = [(32.0, 48.0, 0.0, 38.0, 6.4), (24.0, 50.0, -24.0, 26.0, 5.0), (41.0, 50.0, 20.0, 29.0, 5.2),
            (17.0, 53.0, -46.0, 16.0, 3.6), (47.0, 53.0, 44.0, 17.0, 3.8)]


def crystal_pts(bx, by, ang, ln, hw):
    pts = [(-hw, 0.0), (-hw, -ln * 0.72), (0.0, -ln), (hw, -ln * 0.72), (hw, 0.0), (0.0, hw * 0.9)]
    c, s_ = math.cos(math.radians(ang)), math.sin(math.radians(ang))
    return [(bx + px * c - py * s_, by + px * s_ + py * c) for px, py in pts]


def crystals():
    s = 64
    img = Image(s, s)
    for k in (3, 4, 1, 2, 0):
        bx, by, ang, ln, hw = CRYSTALS[k]
        cr = Forge()
        cr.facets(crystal_pts(bx, by, ang, ln, hw), bevel=0.9, top=0.6, z=0.0, ridge=0.55)
        cr.build(s, s)
        cr.draw(img, VIOLET, shade=0.4, offset=(0.8, 1.2), blur=0.7, spec=1.0, gloss=40, gain=1.35, depth=1.2,
                tone=lambda x, y: 0.05 - 0.08 * (y - 30.0) / 30.0)
    g = Forge()
    g.shape(lambda x, y: sd_ellipse(x, y, 32.0, 54.0, 13.0, 4.2), (18, 49, 46, 59), bevel=1.6, top=1.6, z=0.0)
    g.dome(32.0, 59.0, 2.2, 1.0)
    g.build(s, s)
    g.draw(img, GOLD, shade=0.5, offset=(0.8, 1.2), blur=0.7, spec=0.9, gloss=30, gain=1.25)
    return img.save("crystals.png")


def crystals_glow():
    s = 64
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            a = 0.0
            for (bx, by, ang, ln, hw) in CRYSTALS:
                c, s_ = math.cos(math.radians(ang)), math.sin(math.radians(ang))
                # along the crystal's axis: a core light, brighter toward its tip
                u = (X - bx) * c + (Y - by) * s_
                v = -((X - bx) * -s_ + (Y - by) * c)
                t = clamp(v / ln)
                d = math.hypot(u, v - clamp(v, 0.0, ln))
                a = max(a, (0.3 + 0.35 * t) * math.exp(-(d / (hw * 0.7)) ** 2) + 0.1 * math.exp(-(d / (hw * 1.8)) ** 2))
            r = math.hypot(X - 32, Y - 34)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(26.0, 31.0, r))
    return img.save("crystals_glow.png")


# --- The arcwine bottle (bottle.png, bottle_glow.png) ----------------------------------------------------------------------
# bottle.png 64 x 128: a tall, slender bottle of violet glass (its foot at y 124), its arcwine glowing inside, a gold
# filigree collar round its neck, a gold cap and a small crystal stopper; bottle_glow.png the wine's faint light (white).

def bottle_hw(y):
    """Half width of the bottle at y: a long teardrop body (widest 17 at y 92) narrowing to a neck (4.2) from y 52 up."""
    if y < 30.0:
        return 0.0
    if y < 52.0:
        return 4.4
    if y < 70.0:
        t = (y - 52.0) / 18.0
        return 4.4 + 12.0 * smoothstep(0.0, 1.0, t)
    t = (y - 70.0) / 54.0
    return 16.4 + 1.2 * math.sin(math.pi * clamp(t * 1.3)) - 2.5 * t ** 6


def bottle_d(x, y):
    if y < 30.0 or y > 124.0:
        return min(abs(y - 30.0), abs(y - 124.0)) + max(0.0, abs(x - 32.0) - bottle_hw(min(max(y, 30.0), 124.0)))
    return max(abs(x - 32.0) - bottle_hw(y), y - 124.0, 30.0 - y)


def bottle():
    w, h = 64, 128
    img = Image(w, h)
    for y in range(26, 126):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            cv = 0.0
            for j in range(3):
                for i in range(3):
                    if bottle_d(X + (i - 1) / 3, Y + (j - 1) / 3) < 0:
                        cv += 1 / 9
            if cv <= 0:
                continue
            hw = max(1.0, bottle_hw(Y))
            u = (X - 32.0) / hw
            inside = -bottle_d(X, Y)
            wine = Y > 72.0
            if wine:
                k = clamp(1 - abs(u + 0.1) ** 1.6)
                col = ramp([(0.0, (0.2, 0.04, 0.36)), (0.5, (0.46, 0.14, 0.66)), (1.0, (0.78, 0.44, 0.95))], k)
            else:
                col = (0.22, 0.12, 0.42)
            edge = math.exp(-(inside / 2.2) ** 2)
            col = mix(col, (0.5, 0.36, 0.86), 0.5 * edge)
            hi = 0.85 * math.exp(-((u + 0.55) / 0.1) ** 2) * smoothstep(54.0, 74.0, Y) * (1 - smoothstep(100.0, 118.0, Y))
            col = mix(col, (0.98, 0.95, 1.0), hi)
            a = (0.97 if wine else 0.7 + 0.25 * edge) * cv
            img.over(y * w + x, col, a)
    # the meniscus line of the wine
    tint_in(img, lambda x, y: cover(abs(y - 72.5) - 0.5, 0.6) * (1 if abs(x - 32) < bottle_hw(72.5) - 1 else 0),
            (1.0, 0.85, 1.0), 0.8, ref=0.3, floor=1.0)
    g = Forge()
    g.shape(lambda x, y: sd_box(x, y, 32.0, 31.0, 5.6, 3.0, 1.0), (26, 27, 38, 35), bevel=1.2, top=1.4, z=1.0)
    g.shape(lambda x, y: sd_ellipse(x, y, 32.0, 52.0, 6.2, 2.0), (25, 49, 39, 55), bevel=1.0, top=1.4, z=1.0)
    for sgn in (-1, 1):
        g.bar(bezier((32.0, 54.0), (32.0 + sgn * 6.0, 56.0), (32.0 + sgn * 10.0, 60.0), (32.0 + sgn * 11.0, 66.0), 12), 0.9, 0.7, 1.0)
        g.bar(spiral_pts(32.0 + sgn * 9.0, 68.0, 2.4, 0.5, 0.0 if sgn < 0 else 180.0, 0.9 * sgn, 14), 0.8, 0.6, 1.0)
    g.dome(32.0, 59.0, 1.5, 1.4)
    g.build(w, h)
    g.draw(img, GOLD, shade=0.55, offset=(0.8, 1.2), blur=0.7, spec=0.9, gloss=30, gain=1.25)
    st = Forge()
    st.facets([(32.0, 17.0), (36.0, 22.0), (35.0, 28.0), (29.0, 28.0), (28.0, 22.0)], bevel=0.8, top=0.6, z=2.0, ridge=0.5)
    st.build(w, h)
    st.draw(img, VIOLET, shade=0.45, offset=(0.6, 0.9), blur=0.5, spec=1.0, gloss=40, gain=1.3)
    shadow(img, (0, 116, w, 126), lambda x, y: cover(sd_ellipse(x, y, 33.0, 122.5, 14.0, 1.6), 1.0), (0.0, 0.0), 1.0, 0.5)
    return img.save("bottle.png")


def bottle_glow():
    w, h = 64, 128
    img = white(w, h)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            d = bottle_d(X, Y)
            inside = Y > 72.0
            a = (0.55 * cover(d + 1.5, 1.2) if inside else 0.0) + 0.3 * math.exp(-(max(d, 0.0) / 6.0) ** 2) * smoothstep(60.0, 80.0, Y)
            r = math.hypot((X - 32.0) / 30.0, (Y - 96.0) / 30.0)
            img.a[y * w + x] = clamp(a) * (1 - smoothstep(0.85, 1.0, r))
    return img.save("bottle_glow.png")


# --- Lights (mote.png, glint.png, ember.png, petal.png) --------------------------------------------------------------------

def mote():
    s = 32
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 16, y + 0.5 - 16)
            a = math.exp(-(d / 2.6) ** 2) + 0.45 * math.exp(-(d / 6.5) ** 2)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(12.0, 15.0, d))
    return img.save("mote.png")


def star(s, arm, core, halo, rays=0.85, diag=0.3, cut=None):
    img = white(s, s)
    c = s / 2
    cut = cut or c - 1
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5 - c, y + 0.5 - c
            d = math.hypot(X, Y)
            st_ = math.exp(-(abs(X) * abs(Y)) / (arm * 0.22)) * math.exp(-(d / arm) ** 2)
            dg = diag * math.exp(-(abs(X + Y) * abs(X - Y)) / (arm * 0.33)) * math.exp(-(d / (arm * 0.5)) ** 2)
            a = rays * st_ + dg + math.exp(-(d / core) ** 2) + halo[0] * math.exp(-(d / halo[1]) ** 2)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(cut - 2.5, cut, d))
    return img


def glint():
    return star(32, 9.0, 1.6, (0.12, 5.0)).save("glint.png")


def ember():
    s = 32
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 16, y + 0.5 - 16)
            a = cover(d - 1.5, 0.9) + 0.5 * math.exp(-(d / 3.2) ** 2) + 0.2 * math.exp(-(d / 7.0) ** 2)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(12.5, 15.0, d))
    return img.save("ember.png")


def petal():
    """32 x 32, its own colour: a pale lily petal, pointed, a soft lavender blush toward its base, lit from the top left."""
    s = 32
    img = Image(s, s)

    def sample(x, y):
        lx, ly = local(x, y, 16.0, 16.0, -35.0)
        # a lily petal: long and pointed at its tip (up), rounded at its base, a little curled
        d = max(math.hypot(lx - 9.5, ly - 2.0) - 14.0, math.hypot(lx + 9.5, ly - 2.0) - 14.0)
        d = max(d, ly - 12.0)
        z = 2.4 * clamp(-d / 4.5) ** 0.6 - 0.6 * math.exp(-(lx / 1.0) ** 2) * smoothstep(-12.0, 6.0, ly)
        col = mix((0.99, 0.97, 1.0), (0.86, 0.66, 1.0), clamp((ly + 4.0) / 16.0))
        return d, z, col, 0.6

    shade_surface(img, 0, 0, s, s, sample, depth=1.0, gain=0.9, spec=0.3, gloss=20)
    return img.save("petal.png")


# --- Controls (tab.png, tab_selected.png, button*.png, edge.png, line.png) ------------------------------------------------

def plate(material, outer, w=128, h=32, bevel=2.2, tone=None, rim=None, rim_w=1.6, dark_bevel=0.35, spec=0.3):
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
    if rim:
        b = Metal()
        b.shape(lambda x, y: max(outer(x, y), -(outer(x, y) + rim_w)), (0, 0, w, h), bevel=0.8, top=0.8, z=0.3)
        b.build(w, h)
        b.draw(img, rim, shade=0.35, offset=(0.5, 0.8), blur=0.6, spec=0.6, gloss=26)
    return img


TAB_PTS = (bezier((1.0, 16.0), (3.5, 8.0), (9.0, 2.5), (17.0, 1.0), 12) + [(127.0, 1.0), (127.0, 31.0), (17.0, 31.0)]
           + bezier((17.0, 31.0), (9.0, 29.5), (3.5, 24.0), (1.0, 16.0), 12)[1:-1])
TAB_OUTER = poly(TAB_PTS)[0]


def tabs():
    gr = Noise(91901, 32, 8)
    for name, sel in (("tab.png", False), ("tab_selected.png", True)):
        if sel:
            img = plate(VIOLET, TAB_OUTER, tone=lambda x, y: -0.36 - 0.05 * (y - 16) / 16 + 0.03 * gr.fbm(x / 8, y / 8, 2),
                        rim=GOLD, rim_w=2.2, bevel=2.4, spec=0.5)
            # the arcane line: a fine bright ley line along the tab
            tint_in(img, lambda x, y: cover(abs(y - 25.5) - 0.7, 0.6) * (1 - smoothstep(116.0, 124.0, x)) * smoothstep(16.0, 22.0, x),
                    (0.78, 0.9, 1.0), 1.0, ref=0.08, floor=1.0)
        else:
            img = plate(INDIGO, TAB_OUTER, tone=lambda x, y: 0.06 - 0.06 * (y - 16) / 16 + 0.04 * gr.fbm(x / 8, y / 8, 2),
                        rim=GOLDD, rim_w=1.3, bevel=2.2)
        gm = Forge()
        gm.facets([(8.5, 12.0), (12.0, 16.0), (8.5, 20.0), (5.0, 16.0)], bevel=0.7, top=0.6, z=2.0, ridge=0.5)
        gm.build(128, 32)
        gm.draw(img, VIOLET if not sel else SILVER, shade=0.45, offset=(0.4, 0.6), blur=0.4, spec=1.0, gloss=36, gain=1.3)
        img.save(name)


BUTTON_OUTER = convex_sdf([(0.5, 8.0), (8.0, 0.5), (120.0, 0.5), (127.5, 8.0), (127.5, 24.0), (120.0, 31.5),
                           (8.0, 31.5), (0.5, 24.0)])[0]


def buttons():
    def rows(y):
        return -0.1 * (y - 16) / 16 + 0.05 * smoothstep(13.0, 12.0, y)

    for name, material, lift, rim, rim_w in (("button.png", GOLDD, -0.3, GOLD, 2.0),
                                             ("button_plain.png", INDIGO, 0.08, GOLDD, 1.4),
                                             ("button_danger.png", CRIMSON, -0.25, GOLD, 1.8)):
        img = plate(material, BUTTON_OUTER, tone=lambda x, y, lift=lift: rows(y) + lift, rim=rim, rim_w=rim_w,
                    dark_bevel=0.4, spec=0.45)
        g = Forge()
        for cx in (6.2, 121.8):
            g.facets([(cx, 12.5), (cx + 3.0, 16.0), (cx, 19.5), (cx - 3.0, 16.0)], bevel=0.6, top=0.5, z=1.0, ridge=0.5)
        g.build(128, 32)
        g.draw(img, VIOLET, shade=0.45, offset=(0.4, 0.6), blur=0.5, spec=1.0, gloss=36, gain=1.3)
        img.save(name)


def line():
    w, h = 64, 16
    img = white(w, h)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            d = abs(Y - 8.0)
            a = cover(d - 0.7, 0.6) + 0.35 * math.exp(-(d / 2.0) ** 2)
            for c in (16.0, 48.0):
                dd = abs(X - c) + abs(Y - 8.0) * 1.5
                a += cover(dd - 3.0, 0.7) + 0.35 * math.exp(-(dd / 3.6) ** 2)
            img.a[y * w + x] = clamp(a)
    return img.save("line.png")


def edge():
    w, h = 64, 16
    img = white(w, h)
    n1, n2 = Noise(92101, 16, 4), Noise(92102, 32, 8)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            depth = 5.0 + 3.0 * n1.fbm(X / 4, 0.5, 2)
            a = clamp(1 - Y / depth) ** 1.4 * (0.85 + 0.15 * n2.fbm(X / 2, Y / 2, 2))
            a += 0.25 * math.exp(-(Y / (depth * 1.4)) ** 2)
            img.a[y * w + x] = clamp(a) * (1 - smoothstep(10.0, 15.5, Y))
    return img.save("edge.png")


# --- Previews (looked at while making; not shipped) ---------------------------------------------------------------------

def _rot_sample(src, u, v):
    if 0 <= u < src.w and 0 <= v < src.h:
        i = int(v) * src.w + int(u)
        return src.r[i], src.g[i], src.b[i], src.a[i]
    return 0.0, 0.0, 0.0, 0.0


def place(dst, src, cx, cy, k, ang=0.0, add=None, crop=None, alpha=1.0, sx=None, sy=None):
    """src drawn into dst with its top left at (cx, cy), at scale k (or sx across, sy down), turned ang degrees about
    (cx, cy); add: a colour, src's alpha laid on as that light; crop (u0, v0, u1, v1) in src pixels."""
    sx = sx or k
    sy = sy or k
    ca, sa = math.cos(math.radians(ang)), math.sin(math.radians(ang))
    R = max(src.w * sx, src.h * sy) * 1.5
    for y in range(max(0, int(cy - R)), min(dst.h, int(cy + R))):
        for x in range(max(0, int(cx - R)), min(dst.w, int(cx + R))):
            dx, dy = x + 0.5 - cx, y + 0.5 - cy
            u, v = (dx * ca + dy * sa) / sx, (-dx * sa + dy * ca) / sy
            if crop is not None and not (crop[0] <= u < crop[2] and crop[1] <= v < crop[3]):
                continue
            r, g, b, a = _rot_sample(src, u, v)
            a *= alpha
            if a <= 0:
                continue
            i = y * dst.w + x
            if add:
                dst.r[i] = min(1.0, dst.r[i] + add[0] * a)
                dst.g[i] = min(1.0, dst.g[i] + add[1] * a)
                dst.b[i] = min(1.0, dst.b[i] + add[2] * a)
            else:
                dst.over(i, (r, g, b), a)


def save_preview(img, name):
    path = os.path.join(os.environ.get("PREV", "."), name)
    write_png(path, img.w, img.h, (img.r, img.g, img.b, img.a))
    print("  preview", path)


BG = (0.06, 0.045, 0.12, 1.0)


def goblet_big():
    """The goblet at x2: empty, a third full, two thirds, full, and full and glowing, on dark indigo."""
    gb, wn, mn, gl = load("goblet.png"), load("wine.png"), load("meniscus.png"), load("goblet_glow.png")
    K = 2
    pad = 24
    img = Image(5 * (GW * K + pad) + pad, GH * K + 2 * pad, BG)
    top, bot = WINE_TOP * GH, BOWL[1] * GH
    for k, f in enumerate((0.0, 1 / 3, 2 / 3, 1.0, 1.0)):
        ox, oy = pad + k * (GW * K + pad), pad
        if k == 4:
            place(img, gl, ox, oy, K, add=ARCANE_C, alpha=0.85)
        if f > 0:
            lv = bot - f * (bot - top)
            place(img, wn, ox, oy, K, crop=(0, lv, GW, GH))
            hw = hw_in(lv * K2) / K2
            # the meniscus sized to the bowl at the level (the engine's job)
            mw = hw * 2 * 128.0 / 118.0
            place(img, mn, ox + (GW / 2 - mw / 2) * K, oy + (lv - 8.0 * mw / 128.0) * K, 0, sx=mw / 128.0 * K,
                  sy=mw / 128.0 * K, add=(1.0, 0.8, 1.0), alpha=0.9)
        place(img, gb, ox, oy, K)
    save_preview(img, "goblet_big.png")


def lines_big():
    """A corner of an outline traced by the ley lines (two edges, the trail stretched along each, the head at its front),
    the flare and the sigil, at x2 on dark indigo."""
    tr, hd, fl, sg, st = load("trail.png"), load("head.png"), load("flare.png"), load("sigil.png"), load("stream.png")
    K = 2
    img = Image(900, 560, BG)
    # an outline: the bottom edge from x 40 to 360 (y 480), up the right side to y 120: a quad per edge, the trail's
    # bright end at the head (the right side's head at the top)
    col = VIOLET_C
    place(img, tr, 40, 480 - 16, 0, sx=320 / 256.0, sy=1.0 * K / 2, add=col)
    place(img, tr, 344, 480, 0, ang=-90.0, sx=360 / 256.0, sy=1.0, add=col)
    place(img, hd, 360 - 32, 120 - 32, 1.0, add=(0.95, 0.85, 1.0))
    place(img, fl, 430, 60, 2.0, add=ARCANE_C)
    place(img, sg, 690, 60, 1.5, add=ARCANE_C)
    place(img, sg, 690, 300, 1.5, add=VIOLET_C, alpha=0.6)
    for k in range(3):
        place(img, st, 450 + k * 40, 330 + 0, 1.0, add=WINE_C)
    place(img, st, 600, 300, 1.0, sx=1.0, sy=1.8, add=WINE_C)
    save_preview(img, "lines_big.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "frame.png": (64, 256), "frame_outer.png": (64, 256), "ley_side.png": (64, 256),
         "ley_side_outer.png": (64, 256), "top.png": (256, 64), "gems.png": (256, 64), "base.png": (256, 32),
         "corner_tl.png": (64, 64), "corner_tr.png": (64, 64), "corner_bl.png": (64, 64), "corner_br.png": (64, 64),
         "crest.png": (128, 128), "glow.png": (128, 128), "lamp.png": (64, 256), "lamp_glow.png": (64, 256),
         "crystals.png": (64, 64), "crystals_glow.png": (64, 64), "bottle.png": (64, 128), "bottle_glow.png": (64, 128),
         "mote.png": (32, 32), "glint.png": (32, 32), "ember.png": (32, 32), "petal.png": (32, 32),
         "tab.png": (128, 32), "tab_selected.png": (128, 32), "button.png": (128, 32), "button_plain.png": (128, 32),
         "button_danger.png": (128, 32), "edge.png": (64, 16), "line.png": (64, 16),
         "goblet.png": (128, 256), "wine.png": (128, 256), "meniscus.png": (128, 16), "goblet_glow.png": (128, 256),
         "trail.png": (256, 32), "head.png": (64, 64), "flare.png": (128, 128), "sigil.png": (128, 128),
         "stream.png": (32, 128)}

WHITE = ["glow.png", "ley_side.png", "ley_side_outer.png", "gems.png", "lamp_glow.png", "crystals_glow.png",
         "bottle_glow.png", "mote.png", "glint.png", "ember.png", "edge.png", "line.png", "meniscus.png",
         "goblet_glow.png", "trail.png", "head.png", "flare.png", "sigil.png", "stream.png"]


def report(label, good):
    print("  %s%s" % (label, "" if good else "  <-- FAILS"))
    return good


def check_engine():
    """The goblet's canvas geometry (the engine's numbers), the wine even top to bottom, the trail bright at its right."""
    ok = True
    w, h, px = read_rgba("goblet.png")
    rim_y = MOUTH[1] * h
    # the rim: solid gold across the mouth at its line
    row = int(rim_y)
    xs = [x for x in range(w) if px[row * w + x][3] > 128]
    ok &= report("goblet.png rim at y %d spans x %d..%d (Mouth %.1f..%.1f)" % (row, xs[0], xs[-1] + 1, MOUTH[0] * w,
                                                                              MOUTH[2] * w),
                 abs(xs[0] - MOUTH[0] * w) <= 1.5 and abs(xs[-1] + 1 - MOUTH[2] * w) <= 1.5)
    ys = [y for y in range(h) if any(px[y * w + x][3] > 128 for x in range(w))]
    ok &= report("goblet.png drawn y %d..%d (the rim's top a little over %.1f, the foot's bottom %.1f)" % (
        ys[0], ys[-1] + 1, rim_y, FOOT * h), rim_y - 6 <= ys[0] <= rim_y and abs(ys[-1] + 1 - FOOT * h) <= 1.5)
    frow = int(round(FOOT * h - FOOT_RY / K2))
    fx = [x for x in range(w) if px[frow * w + x][3] > 128]
    ok &= report("goblet.png foot at y %d spans x %d..%d (%.1f..%.1f)" % (frow, fx[0], fx[-1] + 1, 0.24 * w, 0.76 * w),
                 abs(fx[0] - 0.24 * w) <= 3 and abs(fx[-1] + 1 - 0.76 * w) <= 3)
    # the bowl: see-through (its middle faint) but there
    mid = px[int(0.3 * h) * w + w // 2][3]
    ok &= report("goblet.png bowl's middle alpha %d (faint glass, 15..90)" % mid, 15 <= mid <= 90)
    ok &= check_edges("goblet.png")
    w, h, px = read_rgba("wine.png")
    ys = [y for y in range(h) if any(px[y * w + x][3] > 128 for x in range(w))]
    ok &= report("wine.png drawn y %d..%d (top %.1f, the bowl's bottom %.1f)" % (ys[0], ys[-1] + 1, WINE_TOP * h, BOWL[1] * h),
                 abs(ys[0] - WINE_TOP * h) <= 1.0 and abs(ys[-1] + 1 - BOWL[1] * h) <= 2.0)
    # even top to bottom: down the middle column the colour is the same on every row of the wine's straight part
    cols = [px[y * w + w // 2] for y in range(ys[0] + 1, int(0.4 * h))]
    spread = max(max(abs(c[k] - cols[0][k]) for c in cols) for k in range(4))
    ok &= report("wine.png even top to bottom (middle column, largest channel step %d)" % spread, spread <= 2)
    w, h, px = read_rgba("trail.png")
    lft, rgt = px[16 * w + 2][3], px[16 * w + w - 3][3]
    ok &= report("trail.png faint at its left (%d), bright at its right (%d), clear top and bottom" % (lft, rgt),
                 lft < 10 and rgt > 240 and check_edges("trail.png", ("left", "right")))
    return ok


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("frame.png", (False,)), ("frame_outer.png", (False,)),
                       ("ley_side.png", (False,)), ("ley_side_outer.png", (False,)), ("top.png", (True,)),
                       ("gems.png", (True,)), ("base.png", (True,)), ("line.png", (True,)), ("edge.png", (True,)),
                       ("stream.png", (False,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "glow.png", "mote.png", "glint.png", "ember.png", "petal.png", "corner_tl.png",
                 "corner_tr.png", "corner_bl.png", "corner_br.png", "lamp.png", "lamp_glow.png", "crystals.png",
                 "crystals_glow.png", "bottle.png", "bottle_glow.png", "goblet_glow.png", "head.png", "flare.png",
                 "sigil.png", "meniscus.png"):
        ok &= check_edges(name, ())
    for name, sides in (("top.png", ("left", "right")), ("gems.png", ("left", "right")), ("base.png", ("left", "right")),
                        ("frame.png", ("top", "bottom")), ("frame_outer.png", ("top", "bottom")),
                        ("ley_side.png", ("top", "bottom")), ("ley_side_outer.png", ("top", "bottom")),
                        ("line.png", ("left", "right")), ("edge.png", ("left", "right", "top")),
                        ("stream.png", ("top", "bottom"))):
        ok &= check_edges(name, sides)
    for name in ("corner_tl.png", "corner_tr.png", "corner_bl.png", "corner_br.png"):
        w, h, px = read_rgba(name)
        lo, hi = int(CORNER_LO) + 1, int(CORNER_HI) - 1
        least = min(px[y * w + x][3] for y in range(lo, hi) for x in range(lo, hi))
        ok &= report("solid %-15s least alpha inside %d..%d: %d" % (name, lo, hi, least), least == 255)
    for name in ("button_plain.png", "button.png", "button_danger.png"):
        ok &= check_middle(name)
    for name in WHITE:
        ok &= check_white(name)
    col, lu, cov = stats("body.png")
    ok &= report("body.png  mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f" % (col[0], col[1], col[2], lu, cov),
                 0.06 < lu < 0.2 and cov > 0.99 and all(abs(col[c] - BODY_MEAN[c]) < 0.01 for c in range(3)))
    for name in ("tab.png", "tab_selected.png", "button_plain.png", "button.png", "button_danger.png"):
        col, lu, cov = stats(name)
        ok &= report("plate %-17s mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f" % (
            name, col[0], col[1], col[2], lu, cov), lu < 0.42 and cov > 0.85)
    ok &= check_engine()
    return ok


MAKERS = [goblet, wine, meniscus, goblet_glow, trail, head, flare, sigil, stream, body, frame, ley_side, top, gems, base,
          corners, crest, glow, lamp, lamp_glow, crystals, crystals_glow, bottle, bottle_glow, mote, glint, ember, petal,
          tabs, buttons, line, edge]
PREVIEWS = [goblet_big, lines_big]


def main():
    os.makedirs(OUT, exist_ok=True)
    only = set(sys.argv[1:])
    for make in MAKERS + PREVIEWS:
        if (only and make.__name__ not in only) or (not only and make in PREVIEWS):
            continue
        print("--", make.__name__)
        make()
    if not only:
        if not check():
            sys.exit("checks failed")
        print("checks passed")


if __name__ == "__main__":
    main()
