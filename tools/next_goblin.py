#!/usr/bin/env python3
# Makes the Races - Goblin theme's art (a BetterBags Next theme): Undermine's casino boomtown at night, blackened riveted
# scrap iron, polished gold and brass, chrome, buzzing neon, marquee bulbs and hazard stripes; and the jackpot engine's
# art (the one-armed bandit, its lever and reels, the coin, the rocket). See themes/next/Goblin.lua for the research and
# what is this theme's own, and the "canvas geometry" block below for the numbers the engine reads from the theme's data.
# Lit from the top left, supersampled at the edges. Every random source is seeded: runs are byte-identical. Standard
# library only; the shared drawing helpers (PNG, height fields, checks) are tools/next_troll.py's, copied. Run from the
# addon's root:
#   python3 tools/next_goblin.py              (everything, then the checks)
#   python3 tools/next_goblin.py slot reel    (only those)
#   PREV=<folder> python3 tools/next_goblin.py slot_big rocket_big coins_big   (previews of the engine's art, not shipped)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Goblin")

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
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55: blackened scrap iron, polished gold, brass, chrome
# (a mirror: dark horizon band below its light), Bilgewater red enamel, hazard yellow, bone, timber, goblin green.

BODY_MEAN = (0.11, 0.12, 0.12)
IRON = [(0.0, (0.015, 0.018, 0.018)), (0.3, (0.06, 0.07, 0.07)), (0.55, (0.15, 0.165, 0.16)),
        (0.8, (0.3, 0.32, 0.31)), (1.0, (0.56, 0.58, 0.56))]
IRONL = [(0.0, (0.03, 0.035, 0.035)), (0.3, (0.12, 0.13, 0.13)), (0.55, (0.27, 0.285, 0.28)),
         (0.8, (0.46, 0.48, 0.46)), (1.0, (0.72, 0.74, 0.7))]
GOLD = [(0.0, (0.2, 0.1, 0.01)), (0.3, (0.52, 0.3, 0.05)), (0.55, (0.86, 0.6, 0.16)), (0.8, (1.0, 0.83, 0.38)),
        (1.0, (1.0, 0.97, 0.78))]
BRASS = [(0.0, (0.16, 0.1, 0.03)), (0.3, (0.42, 0.29, 0.1)), (0.55, (0.72, 0.55, 0.26)), (0.8, (0.9, 0.76, 0.46)),
         (1.0, (1.0, 0.95, 0.76))]
CHROME = [(0.0, (0.05, 0.055, 0.07)), (0.25, (0.22, 0.24, 0.29)), (0.45, (0.62, 0.66, 0.72)),
          (0.6, (0.44, 0.47, 0.53)), (0.78, (0.84, 0.88, 0.93)), (1.0, (1.0, 1.0, 1.0))]
RED = [(0.0, (0.1, 0.01, 0.01)), (0.3, (0.4, 0.035, 0.03)), (0.55, (0.76, 0.1, 0.08)), (0.8, (0.95, 0.32, 0.25)),
       (1.0, (1.0, 0.74, 0.66))]
HAZARD = [(0.0, (0.2, 0.13, 0.0)), (0.3, (0.55, 0.4, 0.02)), (0.55, (0.95, 0.76, 0.08)), (0.8, (1.0, 0.9, 0.4)),
          (1.0, (1.0, 0.98, 0.8))]
BONE = [(0.0, (0.15, 0.13, 0.1)), (0.3, (0.46, 0.41, 0.31)), (0.55, (0.8, 0.74, 0.58)), (0.8, (0.93, 0.89, 0.74)),
        (1.0, (1.0, 0.98, 0.9))]
TIMBER = [(0.0, (0.05, 0.03, 0.015)), (0.3, (0.2, 0.12, 0.06)), (0.55, (0.42, 0.27, 0.14)), (0.8, (0.6, 0.42, 0.24)),
          (1.0, (0.8, 0.64, 0.42))]
GREEN = [(0.0, (0.02, 0.08, 0.02)), (0.3, (0.1, 0.3, 0.08)), (0.55, (0.36, 0.66, 0.2)), (0.8, (0.6, 0.86, 0.36)),
         (1.0, (0.88, 1.0, 0.7))]
SHADE = (0.01, 0.012, 0.012)
GOLD_C = (0.98, 0.78, 0.28)
RED_C = (0.86, 0.14, 0.12)
NEON_C = (1.0, 0.28, 0.66)
GREEN_C = (0.46, 0.78, 0.26)
CREAM_C = (0.98, 0.93, 0.78)
INK = (0.06, 0.035, 0.02)
BULB_C = (1.0, 0.86, 0.5)

# --- The engine's canvas geometry (themes/next/Goblin.lua's Panel.Jackpot reads the same numbers as data) -----------
# Shares of each canvas, x from the left, y from the top. slot.png 256: the cabinet's outline x 0.04..0.86, y 0.02..0.98;
# the marquee crown y 0.02..0.26; three reel windows (holes) y 0.34..0.58, x 0.14..0.32, 0.34..0.52, 0.54..0.72
# (Window {0.14, 0.34, 0.72, 0.58}, Reels 3, gap 0.02); the tray's mouth {0.26, 0.80, 0.62, 0.88}; the lever's pivot
# (0.92, 0.52). lever.png 64 x 256: the hub's centre (0.5, 0.9), the ball (0.5, 0.1). reel.png 64 x 512: 8 symbols of 64,
# the gold coin first. coin.png 256 x 64: face, three-quarter, edge, three-quarter back. rocket.png 256 x 128: nose x 0.04,
# tail x 0.84, axis y 0.5, facing LEFT. flame.png 128 x 64: root (0.0, 0.5), pointing RIGHT.

SLOT = 256
OUTLINE = (0.04, 0.02, 0.86, 0.98)
CROWN = (0.02, 0.26)
WINDOW = (0.14, 0.34, 0.72, 0.58)
REELS, GAP = 3, 0.02
TRAY = (0.26, 0.80, 0.62, 0.88)
PIVOT = (0.92, 0.52)
LEVER_HUB, LEVER_BALL = (0.5, 0.9), (0.5, 0.1)
ROCKET_NOSE, ROCKET_TAIL, ROCKET_AXIS = 0.04, 0.84, 0.5


def windows():
    """The reel windows' rects in slot.png's pixels."""
    w = (WINDOW[2] - WINDOW[0] - GAP * (REELS - 1)) / REELS
    out = []
    for k in range(REELS):
        x0 = WINDOW[0] + k * (w + GAP)
        out.append((x0 * SLOT, WINDOW[1] * SLOT, (x0 + w) * SLOT, WINDOW[3] * SLOT))
    return out


def rect_in(x, y, x0, y0, x1, y1, r=0.4):
    return cover(sd_box(x, y, (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2, (y1 - y0) / 2, r), 0.8)


def stripe(x, y, period=12.0):
    """Hazard stripes running down to the left, half of each period lit, anti-aliased."""
    v = (x + y) % period
    return cover(abs(v - period / 2) - period / 4, 0.8)


def sd_rect(x, y, x0, y0, x1, y1, r=0.0):
    return sd_box(x, y, (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2, (y1 - y0) / 2, r)


def holes_d(x, y):
    return min(sd_rect(x, y, *w, r=2.5) for w in windows())


def star_pts(cx, cy, r0, r1, n=5, a0=-90.0):
    pts = []
    for i in range(2 * n):
        a = math.radians(a0 + i * 180.0 / n)
        r = r0 if i % 2 == 0 else r1
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def gear_d(x, y, cx, cy, r, teeth, depth, hole=0.0, phase=0.0):
    """A gear's distance: a disc of radius r with square-ish teeth depth tall, an optional hole."""
    dx, dy = x - cx, y - cy
    a = math.atan2(dy, dx) + phase
    rr = math.hypot(dx, dy)
    k = 0.5 + 0.5 * math.cos(a * teeth)
    tooth = smoothstep(0.35, 0.65, k)
    d = rr - (r + depth * tooth)
    if hole:
        d = max(d, hole - rr)
    return d


# --- The slot machine (slot.png, slot_bulbs.png, slot_bulbs_b.png) ---------------------------------------------------
# The One-Armed Bandit's front, 256 square: an arched marquee crown of chrome and gold set with bulbs round a sunburst of red
# enamel and gold and a gold coin; the cabinet of Bilgewater red enamel between chrome pillars studded with gold rivets; a
# black lacquered reel panel framed in chrome, its three windows cut clean through (alpha 0; a solid bezel round each, so
# the engine's reel quads, cropped a little larger, hide under it), red payline arrows; a deck with three buttons and a
# coin slot; the chrome tray scooping out, its mouth dark with a few coins; a gold-trimmed plinth with hazard stripes; on
# the right the lever's chrome housing out to the pivot. The bulbs' glow (warm, its own colour, ADD) on two layers that
# alternate, so a crossfade between them chases.

def slot_bulb_list():
    """Every bulb on the cabinet: round the crown's arch and along its foot. Even ones are layer A, odd layer B."""
    out = []
    cx, cy, rx, ry = 115.0, 41.0, 86.0, 28.0
    for i in range(17):
        a = math.radians(180.0 + 180.0 * i / 16)
        out.append((cx + rx * math.cos(a), cy + ry * math.sin(a), 3.4))
    for i in range(12):
        out.append((32.0 + i * (166.0 / 11), 61.5, 2.6))
    return out


def crown_d(x, y):
    return min(sd_rect(x, y, 16.0, 34.0, 214.0, 70.0, 3.0), sd_ellipse(x, y, 115.0, 42.0, 99.0, 37.0))


def cabinet_d(x, y):
    return sd_rect(x, y, 14.0, 64.0, 216.0, 238.0, 4.0)


def slot():
    s = SLOT
    img = Image(s, s)
    gn = Noise(81001, 32, 32)
    # the plinth: gold-trimmed iron, wider, hazard stripes on its face
    p = Forge()
    p.shape(lambda x, y: sd_rect(x, y, 10.5, 230.0, 219.5, 250.5, 2.5), (10, 229, 220, 251), bevel=2.0, top=1.6)
    p.build(s, s)
    p.draw(img, IRON, shade=0.0, spec=0.35, gloss=24, tone=lambda x, y: 0.05 * gn.fbm(x / 8, y / 8, 2))
    hz = lambda x, y: rect_in(x, y, 16.0, 238.0, 214.0, 246.0, 0.5)
    tint_in(img, lambda x, y: hz(x, y) * stripe(x, y), (0.98, 0.8, 0.1), 0.92, ref=0.25)
    g = Forge()
    g.bar([(12.0, 233.5), (218.0, 233.5)], 1.6, 1.6, 2.0)
    g.bar([(12.0, 248.5), (218.0, 248.5)], 1.3, 1.3, 2.0)
    g.build(s, s)
    g.draw(img, GOLD, shade=0.4, offset=(0.6, 0.9), blur=0.6, spec=0.7, gloss=26)
    # the cabinet's body: red enamel, a darker inset panel
    cb = Forge()
    cb.shape(cabinet_d, (14, 64, 216, 238), bevel=4.0, top=2.4)
    cb.build(s, s)
    cb.draw(img, RED, shade=0.6, offset=(1.4, 2.0), blur=1.4, spec=0.6, gloss=30, gain=1.1,
            tone=lambda x, y: -0.04 - 0.08 * (y - 64) / 174 + 0.03 * gn.fbm(x / 16, y / 16, 2))
    # chrome pillars down both sides, gold rivets on them
    pl = Forge()
    for x0, x1 in ((14.0, 27.0), (203.0, 216.0)):
        pl.shape(lambda x, y, x0=x0, x1=x1: sd_rect(x, y, x0, 66.0, x1, 232.0, 3.0), (x0, 66, x1, 232), bevel=5.5, top=4.0)
    pl.build(s, s)
    pl.draw(img, CHROME, shade=0.55, offset=(1.2, 1.6), blur=1.0, spec=0.9, gloss=40, gain=1.3)
    rv = Forge()
    for xc in (20.5, 209.5):
        for k in range(10):
            rv.dome(xc, 74.0 + k * 17.0, 1.9, 3.8)
    rv.build(s, s)
    rv.draw(img, GOLD, shade=0.5, offset=(0.6, 0.9), blur=0.5, spec=0.9, gloss=30)
    # the reel panel: black lacquer framed in chrome, gold pinstripe
    rp = Forge()
    rp.shape(lambda x, y: sd_rect(x, y, 29.0, 79.0, 191.0, 157.0, 4.0), (29, 79, 191, 157), bevel=3.0, top=2.6, z=2.0)
    rp.build(s, s)
    rp.draw(img, CHROME, shade=0.6, offset=(1.2, 1.7), blur=1.1, spec=0.9, gloss=40, gain=1.3)
    lq = Forge()
    lq.shape(lambda x, y: sd_rect(x, y, 33.0, 83.0, 187.0, 153.0, 2.5), (33, 83, 187, 153), bevel=1.2, top=0.4, z=3.0)
    lq.build(s, s)
    lq.draw(img, IRON, shade=0.0, spec=0.5, gloss=30, tone=lambda x, y: -0.25 + 0.05 * (153 - y) / 70)
    # each window's bezel: a raised chrome frame round the hole
    bz = Forge()
    for (x0, y0, x1, y1) in windows():
        bz.shape(lambda x, y, r=(x0, y0, x1, y1): max(sd_rect(x, y, r[0] - 3.2, r[1] - 3.2, r[2] + 3.2, r[3] + 3.2, 4.0),
                                                       -sd_rect(x, y, *r, r=2.5)),
                 (x0 - 4, y0 - 4, x1 + 4, y1 + 4), bevel=1.6, top=1.8, z=3.4)
    bz.build(s, s)
    bz.draw(img, CHROME, shade=0.45, offset=(0.8, 1.2), blur=0.8, spec=0.9, gloss=40, gain=1.3)
    # payline arrows at both ends of the middle row
    mid = (WINDOW[1] + WINDOW[3]) / 2 * s
    for pts in ([(30.5, mid - 3.6), (34.8, mid), (30.5, mid + 3.6)], [(189.5, mid - 3.6), (185.2, mid), (189.5, mid + 3.6)]):
        sd, box = poly(pts)
        a = Forge()
        a.shape(sd, box, bevel=1.0, top=1.0, z=4.0)
        a.build(s, s)
        a.draw(img, RED, shade=0.4, offset=(0.5, 0.7), blur=0.4, spec=0.8, gloss=30)
    # the deck: a chrome ledge, three buttons, a coin slot
    dk = Forge()
    dk.shape(lambda x, y: sd_rect(x, y, 29.0, 162.0, 191.0, 194.0, 3.0), (29, 162, 191, 194), bevel=2.0, top=1.4, z=1.0)
    dk.build(s, s)
    dk.draw(img, IRON, shade=0.5, offset=(1.0, 1.4), blur=0.9, spec=0.5, gloss=30, tone=lambda x, y: -0.06)
    tr = Forge()
    tr.bar([(31.0, 163.5), (189.0, 163.5)], 1.4, 1.4, 2.4)
    tr.bar([(31.0, 192.5), (189.0, 192.5)], 1.2, 1.2, 2.4)
    tr.build(s, s)
    tr.draw(img, GOLD, shade=0.3, offset=(0.4, 0.7), blur=0.5, spec=0.8, gloss=30)
    for bx, mat in ((60.0, RED), (90.0, GOLD), (120.0, GREEN)):
        rim = Forge()
        rim.dome(bx, 178.0, 9.0, 0.0)
        rim.build(s, s)
        rim.draw(img, CHROME, shade=0.55, offset=(0.9, 1.3), blur=0.8, spec=0.9, gloss=40, gain=1.2)
        bt = Forge()
        bt.dome(bx, 178.0, 6.3, 4.0)
        bt.build(s, s)
        bt.draw(img, mat, shade=0.3, offset=(0.4, 0.6), blur=0.5, spec=0.95, gloss=34)
    cs = Forge()
    cs.shape(lambda x, y: sd_rect(x, y, 152.0, 168.0, 182.0, 188.0, 3.0), (152, 168, 182, 188), bevel=2.0, top=2.0, z=1.0)
    cs.build(s, s)
    cs.draw(img, CHROME, shade=0.5, offset=(0.8, 1.2), blur=0.8, spec=0.9, gloss=40, gain=1.3)
    tint_in(img, lambda x, y: rect_in(x, y, 165.8, 171.0, 168.2, 185.0, 0.6), (0.01, 0.01, 0.01), 1.0, ref=0.2, floor=0.05)
    tint_in(img, lambda x, y: rect_in(x, y, 168.2, 171.0, 169.2, 185.0, 0.4), (0.9, 0.92, 0.96), 0.6, ref=0.2)
    # the tray: a chrome scoop, its mouth dark with a few coins catching the light
    tx0, ty0, tx1, ty1 = TRAY[0] * s, TRAY[1] * s, TRAY[2] * s, TRAY[3] * s
    sc = Forge()
    sc.shape(lambda x, y: sd_rect(x, y, tx0 - 8.0, ty0 - 7.0, tx1 + 8.0, ty1 + 7.0, 8.0), (tx0 - 9, ty0 - 8, tx1 + 9, ty1 + 8),
             bevel=5.0, top=3.4, z=1.0)
    sc.build(s, s)
    sc.draw(img, CHROME, shade=0.6, offset=(1.2, 1.8), blur=1.2, spec=0.9, gloss=40, gain=1.3)
    mouth = lambda x, y: cover(sd_rect(x, y, tx0, ty0, tx1, ty1, 5.0), 0.8)
    tint_in(img, mouth, (0.02, 0.015, 0.012), 1.0, ref=0.2, floor=0.02)
    shade_in(img, lambda x, y: mouth(x, y) * clamp((ty1 - y) / (ty1 - ty0)), 0.6)
    cn = Forge()
    rng = random.Random(81002)
    for k in range(9):
        cx, cy = rng.uniform(tx0 + 8, tx1 - 8), ty1 - rng.uniform(3.0, 6.5)
        cn.shape(lambda x, y, cx=cx, cy=cy: sd_ellipse(x, y, cx, cy, 6.0, 2.4), (cx - 7, cy - 3, cx + 7, cy + 3), bevel=1.0,
                 top=1.0, z=1.5)
    cn.build(s, s)
    cn.draw(img, GOLD, shade=0.4, offset=(0.4, 0.8), blur=0.5, spec=0.9, gloss=26, tone=lambda x, y: -0.15)
    # the lever's housing on the right, out to the pivot
    px, py = PIVOT[0] * s, PIVOT[1] * s
    hs = Forge()
    hs.shape(lambda x, y: sd_rect(x, y, 212.0, py - 10.0, px + 3.0, py + 10.0, 4.0), (212, py - 11, px + 4, py + 11), bevel=3.0,
             top=3.0, z=1.5)
    hs.dome(px, py, 11.0, 0.0)
    hs.build(s, s)
    hs.draw(img, CHROME, shade=0.6, offset=(1.2, 1.7), blur=1.0, spec=0.9, gloss=40, gain=1.3)
    sk = Forge()
    sk.dome(px, py, 6.5, 8.0)
    sk.build(s, s)
    sk.draw(img, GOLD, shade=0.4, offset=(0.5, 0.8), blur=0.5, spec=0.9, gloss=30)
    # the crown: gold rim, a dark panel with a sunburst of red enamel and gold, a gold coin in its heart
    cr = Forge()
    cr.shape(crown_d, (16, 5, 214, 70), bevel=3.0, top=2.6)
    cr.build(s, s)
    cr.draw(img, GOLD, shade=0.65, offset=(1.4, 2.0), blur=1.4, spec=0.85, gloss=30, gain=1.2)
    inner = lambda x, y: min(sd_rect(x, y, 22.0, 36.0, 208.0, 66.0, 2.0), sd_ellipse(x, y, 115.0, 43.0, 92.0, 31.0))
    pn = Forge()
    pn.shape(inner, (22, 11, 208, 66), bevel=1.0, top=0.6, z=1.2)
    pn.build(s, s)
    pn.draw(img, IRON, shade=0.0, spec=0.4, gloss=30, tone=lambda x, y: -0.22)
    ccx, ccy = 115.0, 45.0
    for k in range(18):
        a0 = math.radians(180.0 + k * 10.0)
        a1 = math.radians(180.0 + (k + 1) * 10.0)
        tri = [(ccx, ccy), (ccx + 120 * math.cos(a0), ccy + 120 * math.sin(a0)), (ccx + 120 * math.cos(a1), ccy + 120 * math.sin(a1))]
        tsd = poly(tri)[0]
        col = RED_C if k % 2 == 0 else (0.62, 0.42, 0.12)
        tint_in(img, lambda x, y, tsd=tsd: cover(tsd(x, y), 0.6) * cover(inner(x, y) + 4.5, 0.8)
                * smoothstep(12.0, 22.0, math.hypot(x - ccx, y - ccy)), col, 0.8, ref=0.12, floor=0.5,
                box=(22, 8, 208, 64))
    # a gold bar across the crown's foot, its bulbs set in it
    fb = Forge()
    fb.shape(lambda x, y: sd_rect(x, y, 22.0, 57.0, 208.0, 66.0, 2.5), (22, 57, 208, 66), bevel=2.5, top=2.0, z=2.0)
    fb.build(s, s)
    fb.draw(img, RED, shade=0.5, offset=(0.8, 1.2), blur=0.8, spec=0.6, gloss=30)
    co = Forge()
    co.dome(ccx, ccy - 2.0, 15.0, 0.0)
    co.build(s, s)
    co.draw(img, GOLD, shade=0.6, offset=(1.0, 1.5), blur=1.0, spec=0.9, gloss=30, gain=1.2)
    stp = star_pts(ccx, ccy - 2.0, 10.5, 4.4)
    st = Forge()
    ssd = poly(stp)[0]
    st.shape(ssd, (ccx - 11, ccy - 14, ccx + 11, ccy + 9), bevel=2.5, top=2.6, z=13.0)
    st.build(s, s)
    st.draw(img, GOLD, shade=0.35, offset=(0.5, 0.8), blur=0.5, spec=0.95, gloss=30, gain=1.2)
    # the bulbs: chrome sockets, warm glass (unlit), each a little highlight
    for bx, by, br in slot_bulb_list():
        so = Forge()
        so.dome(bx, by, br + 1.5, 2.0)
        so.build(s, s)
        so.draw(img, CHROME, shade=0.45, offset=(0.4, 0.7), blur=0.5, spec=0.9, gloss=40)
        bl = Forge()
        bl.dome(bx, by, br, 4.0)
        bl.build(s, s)
        bl.draw(img, [(0.0, (0.3, 0.18, 0.06)), (0.3, (0.6, 0.42, 0.18)), (0.55, (0.86, 0.7, 0.42)),
                      (0.8, (0.98, 0.9, 0.7)), (1.0, (1.0, 1.0, 0.95))], shade=0.0, spec=1.0, gloss=40)
    # cut the windows clean through
    for y in range(s):
        for x in range(s):
            d = holes_d(x + 0.5, y + 0.5)
            if d < 1.0:
                i = y * s + x
                img.a[i] *= 1 - cover(d, 1.0)
                if img.a[i] < 0.004:
                    img.r[i] = img.g[i] = img.b[i] = img.a[i] = 0.0
    return img.save("slot.png")


def slot_bulbs_layer(name, parity):
    """slot_bulbs.png (layer A, the even bulbs) and slot_bulbs_b.png (B, the odd): each bulb's light in its own warm
    colour, a hot white core on the glass and a soft halo round it, for ADD."""
    s = SLOT
    img = Image(s, s)
    for k, (bx, by, br) in enumerate(slot_bulb_list()):
        if k % 2 != parity:
            continue
        for y in range(max(0, int(by - 14)), min(s, int(by + 15))):
            for x in range(max(0, int(bx - 14)), min(s, int(bx + 15))):
                d = math.hypot(x + 0.5 - bx, y + 0.5 - by)
                core = cover(d - br * 0.8, 0.9)
                halo = 0.55 * math.exp(-(d / (br * 1.6)) ** 2) + 0.2 * math.exp(-(d / (br * 3.0)) ** 2)
                a = clamp(core + halo * (1 - core)) * (1 - smoothstep(11.0, 14.0, d))
                if a <= 0.003:
                    continue
                i = y * s + x
                col = mix(BULB_C, (1.0, 1.0, 0.92), core)
                if a > img.a[i]:
                    img.r[i], img.g[i], img.b[i], img.a[i] = col[0], col[1], col[2], a
    return img.save(name)


def slot_bulbs():
    return slot_bulbs_layer("slot_bulbs.png", 0)


def slot_bulbs_b():
    return slot_bulbs_layer("slot_bulbs_b.png", 1)


# --- The lever (lever.png) ------------------------------------------------------------------------------------------
# 64 x 256: a chrome arm straight up from its hub (centre (32, 230.4)) to a glossy red ball (centre (32, 25.6)), a gold
# collar under the ball, the hub a chrome boss with a gold cap.

def lever():
    w, h = 64, 256
    img = Image(w, h)
    hx, hy = LEVER_HUB[0] * w, LEVER_HUB[1] * h
    bx, by = LEVER_BALL[0] * w, LEVER_BALL[1] * h
    arm = Forge()
    arm.bar([(hx, hy), (bx, by + 10.0)], 5.4, 3.8, 2.0)
    arm.build(w, h)
    arm.draw(img, CHROME, shade=0.6, offset=(1.2, 1.8), blur=1.0, spec=0.95, gloss=40, gain=1.35)
    col = Forge()
    col.shape(lambda x, y: sd_rect(x, y, bx - 6.0, by + 14.0, bx + 6.0, by + 21.0, 2.0), (bx - 7, by + 13, bx + 7, by + 22),
              bevel=2.5, top=2.5, z=1.0)
    col.build(w, h)
    col.draw(img, GOLD, shade=0.45, offset=(0.6, 0.9), blur=0.6, spec=0.9, gloss=30)
    ball = Forge()
    ball.dome(bx, by, 18.5, 0.0)
    ball.build(w, h)
    ball.draw(img, RED, shade=0.6, offset=(1.2, 1.8), blur=1.2, spec=1.0, gloss=46, gain=1.25)
    glow_at(img, bx - 6.0, by - 7.0, 2.4, 0.85, (1.0, 0.96, 0.92), cut=5.5)
    hub = Forge()
    hub.dome(hx, hy, 13.0, 0.0)
    hub.build(w, h)
    hub.draw(img, CHROME, shade=0.6, offset=(1.2, 1.7), blur=1.0, spec=0.95, gloss=40, gain=1.3)
    cap = Forge()
    cap.dome(hx, hy, 6.5, 10.0)
    cap.build(w, h)
    cap.draw(img, GOLD, shade=0.45, offset=(0.6, 0.9), blur=0.6, spec=0.95, gloss=30)
    tint_in(img, lambda x, y: cover(sd_segment(x, y, hx - 3.5, hy - 3.5, hx + 3.5, hy + 3.5) - 0.6, 0.6), INK, 0.8, ref=0.3)
    return img.save("lever.png")


# --- The reel strip (reel.png, reel_blur.png) -----------------------------------------------------------------------
# 64 x 512, opaque, seamless top to bottom: cream reel paper, 8 symbols of 64, each inside its cell's middle 46 (a window
# is 46 wide and 61 tall at the canvas's size: the engine fits the strip as it fits, slivers of the neighbours above and
# below as on a real reel): 1 a gold coin (the jackpot), 2 a rocket, 3 a bomb, 4 a gear, 5 a gem, 6 dynamite, 7 a skull
# on a cog, 8 a gold seven. Each a bold single silhouette with a dark keyline, lit from the top left.

def reel_symbol(img, k, sample, outline=2.0):
    oy = k * 64
    big = Image(128, 128)

    def smp(x, y):
        d, z, c, sh = sample(x / 2.0, y / 2.0)
        return d * 2.0, z * 2.0, c, sh

    # the keyline: the silhouette grown, dark ink
    for y in range(128):
        for x in range(128):
            d = smp(x + 0.5, y + 0.5)[0]
            a = cover(d - outline * 2.0, 1.2)
            if a > 0:
                big.over(y * 128 + x, INK, a)
    shade_surface(big, 0, 0, 128, 128, smp, depth=1.0, gain=1.15, spec=0.6, gloss=26)
    small = down2(big)
    for y in range(64):
        for x in range(64):
            i = y * 64 + x
            if small.a[i] > 0:
                img.over((oy + y) * 64 + x, (small.r[i], small.g[i], small.b[i]), small.a[i])


def tone_col(ramp_, t):
    return ramp(ramp_, t)


def sym_coin(x, y):
    cx, cy, r = 32.0, 32.0, 21.0
    rr = math.hypot(x - cx, y - cy)
    d = rr - r
    z = 2.2 * math.sqrt(max(0.0, 1 - ((rr - (r - 2.2)) / 2.2) ** 2)) if rr > r - 4.4 else 0.9
    if r - 4.4 < rr < r:
        z += 0.25 * (0.5 + 0.5 * math.cos(math.atan2(y - cy, x - cx) * 36))
    sd = sd_poly(x, y, star_pts(cx, cy + 0.5, 11.0, 4.6))
    z += 1.4 * clamp(-sd / 2.0)
    return d, z, (0.95, 0.68, 0.18), 1.0


def sym_rocket(x, y):
    lx, ly = local(x, y, 32.0, 32.0, -45.0)
    # pointing along +lx: tail at -18, nose at +20
    body = sd_capsule(lx, ly, -15.0, 0.0, 10.0, 0.0, 7.5, 7.0)
    nose = sd_poly(lx, ly, [(8.0, -7.0), (22.0, 0.0), (8.0, 7.0)])
    fins = min(sd_poly(lx, ly, [(-18.0, -6.0), (-8.0, -6.0), (-20.0, -15.0)]),
               sd_poly(lx, ly, [(-18.0, 6.0), (-8.0, 6.0), (-20.0, 15.0)]))
    d = smin(smin(body, nose, 2.0), fins, 1.5)
    z = 3.0 * math.sqrt(max(0.0, 1 - (ly / 8.0) ** 2)) if abs(ly) < 8 else 0.5
    col = (0.84, 0.12, 0.1)
    if lx > 9.5:
        col = (0.95, 0.72, 0.25)
    if fins < 0.0 and abs(ly) > 6.5:
        col = (0.95, 0.72, 0.25)
    if math.hypot(lx + 1.0, ly) < 3.4:
        col = (0.55, 0.85, 1.0) if math.hypot(lx + 1.0, ly) < 2.4 else (0.95, 0.72, 0.25)
    return d, z, col, 0.9


def sym_bomb(x, y):
    cx, cy = 30.0, 35.0
    d = math.hypot(x - cx, y - cy) - 15.5
    cap = sd_rect(x, y, 37.0, 16.5, 45.0, 22.0, 1.0)
    cl, ca = local(x, y, 41.0, 19.5, -40.0)
    cap = sd_box(cl, ca, 0.0, 0.0, 4.5, 3.2, 1.0)
    fuse_d, _ = polyline_dt(bezier((43.0, 16.0), (46.0, 11.0), (50.0, 12.0), (52.0, 8.0), 10), x, y)
    fd = fuse_d - 1.4
    dd = min(smin(d, cap, 1.5), fd)
    z = 3.5 * math.sqrt(max(0.0, 1 - (math.hypot(x - cx, y - cy) / 15.5) ** 2))
    col = (0.11, 0.11, 0.13)
    if cap < 0.5 and d > -2.0:
        col, z = (0.85, 0.66, 0.3), 2.0
    if fd < 0 and cap > 0 and d > 0:
        col, z = (0.78, 0.66, 0.5), 0.8
    return dd, z, col, 1.4


def sym_gear(x, y):
    d = gear_d(x, y, 32.0, 32.0, 16.0, 10, 4.5, hole=5.5)
    rr = math.hypot(x - 32.0, y - 32.0)
    z = 1.6 + (0.8 if rr < 12.0 else 0.0) * smoothstep(12.0, 10.5, rr) + 0.4 * smoothstep(8.5, 7.0, rr)
    return d, z, (0.62, 0.66, 0.7), 1.0


GEM_PTS = [(16.0, 26.0), (22.0, 16.0), (42.0, 16.0), (48.0, 26.0), (32.0, 50.0)]


def sym_gem(x, y):
    sdf, _ = convex_sdf(GEM_PTS)
    d = sdf(x, y)
    # facets: the girdle line at y 26, the table between 25 and 39 across; a height from distance, folded on facet lines
    z = 1.2 * clamp(-d / 6.0)
    if y < 26.0:
        z += 1.5 + 0.6 * clamp((26.0 - y) / 10.0)
        if 25.0 < x < 39.0 and y < 24.0:
            z += 0.6
    else:
        z += 1.5 - abs(x - 32.0) * 0.12
    col = (0.2, 0.8, 0.36)
    return d, z, col, 1.5


def sym_dynamite(x, y):
    sticks = [(-14.0, 24.0, 33.0), (0.0, 32.0, 32.0), (14.0, 40.0, 31.0)]
    d = 99.0
    which = None
    for ang, sx, sy in sticks:
        lx, ly = local(x, y, sx, sy, ang)
        dd = sd_box(lx, ly, 0.0, 0.0, 5.0, 15.0, 2.0)
        if dd < d:
            d, which = dd, (lx, ly)
    band = abs(y - 36.0) < 3.0 and d < 0
    fd, _ = polyline_dt(bezier((32.0, 17.0), (31.0, 10.0), (38.0, 10.0), (40.0, 6.0), 10), x, y)
    fd -= 1.3
    dd = min(d, fd)
    lx = which[0] if which else 0.0
    z = 2.4 * math.sqrt(max(0.0, 1 - (lx / 5.0) ** 2)) if abs(lx) < 5 else 0.3
    col = (0.84, 0.14, 0.1)
    if band:
        col, z = (0.12, 0.1, 0.1), z + 0.4
    if which and which[1] < -12.0:
        col = (0.95, 0.85, 0.6)
    if fd < 0 and d > 0:
        col, z = (0.78, 0.66, 0.5), 0.8
    return dd, z, col, 0.8


def sym_skull(x, y):
    cog = gear_d(x, y, 32.0, 32.0, 20.0, 9, 3.6, phase=0.2)
    cran = sd_ellipse(x, y, 32.0, 29.0, 13.0, 12.0)
    jaw = sd_rect(x, y, 24.5, 34.0, 39.5, 44.0, 3.0)
    skull = smin(cran, jaw, 3.0)
    d = cog
    z = 1.0
    col = (0.32, 0.34, 0.36)
    rr = math.hypot(x - 32.0, y - 32.0)
    if rr > 17.0:
        z = 1.4
    if skull < 0:
        z = 2.8 + 1.4 * clamp(-skull / 5.0)
        col = (0.92, 0.88, 0.74)
        eye = min(sd_ellipse(x, y, 27.0, 29.5, 3.6, 3.2), sd_ellipse(x, y, 37.0, 29.5, 3.6, 3.2))
        nose = sd_poly(x, y, [(32.0, 33.0), (30.0, 37.0), (34.0, 37.0)])
        teeth = jaw < 0 and y > 39.0 and abs(((x - 32.0 + 20.0) % 3.4) - 1.7) < 0.55
        if eye < 0:
            col, z = (0.06, 0.04, 0.03), z - 2.0
            if min(math.hypot(x - 27.0, y - 30.0), math.hypot(x - 37.0, y - 30.0)) < 1.1:
                col = (1.0, 0.28, 0.2)
        elif nose < 0 or teeth:
            col, z = (0.08, 0.06, 0.04), z - 1.2
    return d, z, col, 0.8


SEVEN_PTS = [(17.0, 13.0), (47.0, 13.0), (47.0, 20.0), (33.0, 51.0), (23.0, 51.0), (36.5, 21.0), (17.0, 21.0)]


def sym_seven(x, y):
    d = sd_poly(x, y, SEVEN_PTS)
    z = 1.0 + 1.6 * clamp(-d / 3.5)
    return d, z, (0.97, 0.72, 0.2), 1.3


SYMBOLS = [sym_coin, sym_rocket, sym_bomb, sym_gear, sym_gem, sym_dynamite, sym_skull, sym_seven]


def reel_base():
    w, h = 64, 512
    img = Image(w, h, (0.0, 0.0, 0.0, 1.0))
    pn = Noise(81101, 16, 128)
    for y in range(h):
        for x in range(w):
            t = 0.03 * pn.fbm(x / 4.0, y / 4.0, 2)
            edge = 0.1 * (1 - smoothstep(0.0, 9.0, min(x + 0.5, w - x - 0.5)))
            c = CREAM_C
            i = y * w + x
            img.r[i], img.g[i], img.b[i] = c[0] * (0.94 + t - edge), c[1] * (0.94 + t - edge), c[2] * (0.92 + t - edge)
    return img


def reel_img():
    img = reel_base()
    for k, smp in enumerate(SYMBOLS):
        # a soft drop shadow on the paper, down and right
        sh = Image(64, 64)
        shadow(sh, (0, 0, 64, 64), lambda x, y, smp=smp: cover(smp(x, y)[0] - 2.0, 1.0), offset=(1.4, 2.0), blur=1.4,
               strength=0.35, color=(0.25, 0.18, 0.1))
        for y in range(64):
            for x in range(64):
                i = y * 64 + x
                if sh.a[i] > 0:
                    img.over((k * 64 + y) * 64 + x, (sh.r[i], sh.g[i], sh.b[i]), sh.a[i])
        reel_symbol(img, k, smp)
    # the bomb's and the dynamite's sparks, and a glint on the gem: little lights painted over
    for (sx, sy) in ((52.5, 2 * 64 + 7.5), (40.5, 5 * 64 + 5.5)):
        glow_at(img, sx, sy, 2.4, 0.9, (1.0, 0.9, 0.4), cut=6.0)
        glow_at(img, sx, sy, 1.1, 1.0, (1.0, 1.0, 0.95), cut=3.0)
    glow_at(img, 26.0, 4 * 64 + 21.0, 1.6, 0.8, (1.0, 1.0, 1.0), cut=4.0)
    return img


def reel():
    return reel_img().save("reel.png")


def reel_blur():
    """The strip smeared down its length (a box 40 tall, wrapping, so it stays seamless), the paper's tone kept."""
    src = reel_img()
    w, h = src.w, src.h
    out = Image(w, h, (0.0, 0.0, 0.0, 1.0))
    L = 40
    for x in range(w):
        for ch_src, ch_out in ((src.r, out.r), (src.g, out.g), (src.b, out.b)):
            col = [ch_src[y * w + x] for y in range(h)]
            run = sum(col[(y - L // 2) % h] for y in range(L))
            for y in range(h):
                ch_out[y * w + x] = run / L
                run += col[(y + L // 2) % h] - col[(y - L // 2) % h]
    return out.save("reel_blur.png")


# --- The coin (coin.png) ----------------------------------------------------------------------------------------------
# 256 x 64: four poses of a gold coin flipping about its upright axis, each in its own 64 cell (2 clear at the edges):
# its face (a raised milled rim, a star struck in the middle), three-quarter (the face foreshortened, the milled edge
# showing on its right), on edge, three-quarter from the back (a cog struck, the edge on its left). The flip is these
# frames; the light stays at the top left in every one.

def coin_sampler(squash, back, edge_side):
    R = 25.0

    def sample(x, y):
        cx, cy = 32.0, 32.0
        if squash < 0.2:
            # on edge: a narrow milled band
            d = sd_box(x, y, cx, cy, 3.6, R, 3.0)
            z = 2.0 * math.sqrt(max(0.0, 1 - ((x - cx) / 3.6) ** 2)) + 0.35 * (0.5 + 0.5 * math.cos(y * 2.2))
            return d, z, (0.86, 0.58, 0.14), 1.0
        rx = R * squash
        ex = 0.0
        if edge_side:
            ex = 3.8 * (1 - squash) * edge_side
        # the face ellipse and the edge band beside it (the face shifted away from the edge)
        fx = cx - ex * 0.5
        face = sd_ellipse(x, y, fx, cy, rx, R)
        rim_band = sd_ellipse(x, y, fx + ex, cy, rx, R)
        d = min(face, rim_band)
        if face > 0:
            z = 1.4 + 0.3 * (0.5 + 0.5 * math.cos(y * 2.2))
            return d, z, (0.7, 0.45, 0.1), 0.8
        u = (x - fx) / squash
        rr = math.hypot(u, y - cy)
        if rr > R - 5.0:
            z = 3.0 + 2.0 * math.sqrt(max(0.0, 1 - ((rr - (R - 2.5)) / 2.5) ** 2))
            z += 0.3 * (0.5 + 0.5 * math.cos(math.atan2(y - cy, u) * 40))
        else:
            z = 3.0
            if back:
                gd = gear_d(u + cx, y, cx, cy, 10.5, 8, 3.0, hole=4.0)
                z += 1.6 * clamp(-gd / 1.6)
            else:
                sd = sd_poly(u + cx, y, star_pts(cx, cy + 0.6, 13.0, 5.4))
                z += 1.8 * clamp(-sd / 1.8)
        return d, z * squash ** 0.3, (0.97, 0.7, 0.2), 1.0

    return sample


def coin():
    img = Image(256, 64)
    poses = [(1.0, False, 0), (0.62, False, 1), (0.1, False, 0), (0.62, True, -1)]
    for k, (sq, back, side) in enumerate(poses):
        big = Image(128, 128)
        smp = coin_sampler(sq, back, side)
        shade_surface(big, 0, 0, 128, 128, lambda x, y, smp=smp: _scale2(smp(x / 2.0, y / 2.0)), depth=1.0, gain=1.2,
                      spec=0.85, gloss=30)
        sm = down2(big)
        paste(img, sm, k * 64, 0)
    return img.save("coin.png")


def _scale2(t):
    d, z, c, s = t
    return d * 2.0, z * 2.0, c, s


# --- The rocket (rocket.png, flame.png) --------------------------------------------------------------------------------
# rocket.png 256 x 128: a goblin rocket facing LEFT, its nose at x 10, its nozzle's end at x 215, its axis y 64: a
# casing of red enamel plates riveted on brass bands, a brass-ringed porthole, three fins (red, brass-edged), a brass
# nozzle bell; a cheeky grin painted on its nose (a wide mouth of white teeth, one eye with a raised brow). One silhouette.
# flame.png 128 x 64 white (ADD, tinted by the theme): its exhaust pointing RIGHT from its root at (0, 32).

RX0, RX1, RAX = ROCKET_NOSE * 256, ROCKET_TAIL * 256, ROCKET_AXIS * 128
RNOSE_END = 62.0
RBODY_R = 21.0


def rocket_r(x):
    """The casing's radius at x (the ogive nose, the body, the waist before the bell)."""
    if x < RNOSE_END:
        t = clamp((x - RX0) / (RNOSE_END - RX0))
        return RBODY_R * (1 - (1 - t) ** 2) ** 0.62 + 1.2 * t
    if x < 192.0:
        return RBODY_R + 1.2 - 2.2 * smoothstep(176.0, 192.0, x)
    return 0.0


def rocket_sampler():
    fin_top = [(150.0, RAX - 18.0), (192.0, RAX - 18.0), (207.0, RAX - 52.0), (190.0, RAX - 55.0)]
    fin_bot = [(p[0], 2 * RAX - p[1]) for p in fin_top]
    rn = Noise(81201, 16, 8)

    def sample(x, y):
        dy = y - RAX
        r = rocket_r(x)
        if x < RX0 or x >= 192.0:
            body = 99.0
        else:
            body = abs(dy) - r
            body = max(body, RX0 - x)
        bell_r = 13.0 + 6.0 * smoothstep(190.0, 214.0, x)
        bell = max(abs(dy) - bell_r, max(186.0 - x, x - 214.5))
        ft = sd_poly(x, y, fin_top)
        fb = sd_poly(x, y, fin_bot)
        fins = min(ft, fb)
        d = smin(min(body, bell), fins, 2.0)
        # the height: the round of the casing, the fins flat with a bevelled edge
        if body < 0.5 and r > 0:
            z = 1.0 * math.sqrt(max(0.0, r * r - dy * dy))
        elif bell < 0.5:
            z = 0.8 * math.sqrt(max(0.0, bell_r * bell_r - dy * dy))
        else:
            z = 2.5 * clamp(-fins / 3.0)
        col = (0.82, 0.12, 0.1)
        shine = 0.9
        brass = (0.86, 0.66, 0.3)
        if body > 0.5 and bell <= 0.5:
            col, shine = brass, 1.2
            if x > 211.0:
                col = (0.3, 0.2, 0.08)
        elif body > 0.5:
            col = (0.78, 0.1, 0.09)
            if fins > -2.6:
                col = brass
        else:
            # brass bands, rivets on them, panel seams, the porthole
            for bxp in (RNOSE_END, 118.0, 176.0):
                if abs(x - bxp) < 3.5:
                    col, shine = brass, 1.2
                    z += 0.8 * math.sqrt(max(0.0, 1 - ((x - bxp) / 3.5) ** 2))
                    if abs(x - bxp) < 1.4 and abs(((dy + 50.0) % 7.0) - 3.5) < 1.3:
                        z += 0.6
            for sxp in (90.0, 147.0):
                if abs(x - sxp) < 0.7:
                    z -= 0.6
            for rxp in (70.0, 110.0, 126.0, 168.0):
                if abs(((dy + 50.0) % 9.0) - 4.5) < 1.1 and abs(x - rxp) < 1.1:
                    z += 0.7
            ph = math.hypot(x - 96.0, dy + 4.0)
            if ph < 8.5:
                if ph < 6.0:
                    col, shine = (0.25, 0.6, 0.8), 1.5
                    z += 0.2
                else:
                    col, shine = brass, 1.3
                    z += 1.4 * math.sqrt(max(0.0, 1 - ((ph - 7.25) / 1.25) ** 2))
            z += 0.25 * rn.fbm(x / 6, y / 6, 2)
            # the grin: a wide mouth under the axis on the nose, white teeth, a raised brow and one eye above
            mx, my = x - 33.0, dy
            up_ = 1.5 - 0.03 * mx * mx
            lo_ = 9.0 - 0.018 * mx * mx
            if abs(mx) < 15.5 and up_ - 1.0 < my < lo_ + 1.0:
                lip = min(my - up_, lo_ - my)
                if lip < 0.0:
                    col, shine = (0.25, 0.03, 0.03), 0.5
                    z -= 0.3
                else:
                    bite = abs(my - (up_ + lo_) / 2 - 0.4) < 0.55
                    gap = abs(((mx + 30.0) % 3.6) - 1.8) < 0.38
                    col, shine = ((0.2, 0.03, 0.03), 0.4) if bite else ((0.97, 0.95, 0.88), 1.0)
                    if gap and not bite:
                        col = (0.5, 0.45, 0.42)
                    z -= 0.5
            eye = math.hypot(x - 41.0, dy + 9.0)
            if eye < 4.6:
                col = (0.97, 0.95, 0.88)
                if math.hypot(x - 39.2, dy + 9.4) < 2.2:
                    col = (0.05, 0.04, 0.03)
            brow = sd_segment(x, y, 35.5, RAX - 16.5, 46.5, RAX - 14.0) - 1.1
            if brow < 0:
                col = (0.05, 0.04, 0.03)
            if x < 16.0:
                col, shine = brass, 1.2
        return d, z, col, shine

    return sample


def rocket():
    big = Image(512, 256)
    smp = rocket_sampler()
    shade_surface(big, 0, 0, 512, 256, lambda x, y: _scale2(smp(x / 2.0, y / 2.0)), depth=0.9, gain=1.2, spec=0.7, gloss=32)
    img = down2(big)
    return img.save("rocket.png")


def flame():
    w, h = 128, 64
    img = white(w, h)
    nz = Noise(81301, 16, 8)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            t = X / 118.0
            if t >= 1:
                continue
            half = 12.0 * (1.0 + 0.35 * math.sin(math.pi * clamp(t * 1.6))) * (1 - t) ** 0.7
            half *= 0.85 + 0.25 * nz.fbm(X / 10.0, Y / 10.0, 2)
            dy = abs(Y - 32.0)
            if half <= 0.2 or t >= 1:
                continue
            core = math.exp(-(dy / (half * 0.45)) ** 2) * (1 - smoothstep(0.2, 0.75, t))
            body = cover(dy - half, 1.6) * (0.55 + 0.3 * nz.fbm(X / 6.0 + 3, Y / 6.0, 2)) * (1 - smoothstep(0.55, 1.0, t))
            diamonds = 0.25 * (0.5 + 0.5 * math.cos(X / 7.0 * TAU / 2)) * math.exp(-(dy / (half * 0.35)) ** 2) * (1 - t)
            a = clamp(core + body * (1 - core) + diamonds) * smoothstep(0.0, 3.0, X)
            img.a[y * w + x] = clamp(a) * (1 - smoothstep(26.0, 31.0, dy))
    return img.save("flame.png")


# --- Previews (looked at while making; not shipped) ---------------------------------------------------------------------

def _rot_sample(src, u, v):
    if 0 <= u < src.w and 0 <= v < src.h:
        i = int(v) * src.w + int(u)
        return src.r[i], src.g[i], src.b[i], src.a[i]
    return 0.0, 0.0, 0.0, 0.0


def place(dst, src, cx, cy, sx, sy, ox, oy, k, ang=0.0, add=False, crop=None, alpha=1.0, clip=None):
    """src drawn into dst at scale k, its point (ox, oy) at (cx, cy) in dst, turned ang degrees (clockwise on screen),
    crop (u0, v0, u1, v1) a part of src in pixels drawn from its top left at (cx, cy) instead."""
    ca, sa = math.cos(math.radians(ang)), math.sin(math.radians(ang))
    R = max(src.w, src.h) * k * 1.5
    for y in range(max(0, int(cy - R)), min(dst.h, int(cy + R))):
        for x in range(max(0, int(cx - R)), min(dst.w, int(cx + R))):
            if clip is not None and not (clip[0] <= x < clip[2] and clip[1] <= y < clip[3]):
                continue
            dx, dy = x + 0.5 - cx, y + 0.5 - cy
            ux, uy = (dx * ca + dy * sa) / k, (-dx * sa + dy * ca) / k
            u, v = ox + ux, oy + uy
            if crop is not None:
                if not (crop[0] <= u < crop[2] and crop[1] <= v < crop[3]):
                    continue
            r, g, b, a = _rot_sample(src, u, v)
            a *= alpha
            if a <= 0:
                continue
            i = y * dst.w + x
            if add:
                dst.r[i] = min(1.0, dst.r[i] + r * a)
                dst.g[i] = min(1.0, dst.g[i] + g * a)
                dst.b[i] = min(1.0, dst.b[i] + b * a)
            else:
                dst.over(i, (r, g, b), a)


def save_preview(img, name):
    path = os.path.join(os.environ.get("PREV", "."), name)
    write_png(path, img.w, img.h, (img.r, img.g, img.b, img.a))
    print("  preview", path)


def slot_big():
    """The cabinet at x2, twice: lever up, and pulled; reels showing the coin row, both bulb layers lit."""
    sl, sb, sbb, lv, rl = load("slot.png"), load("slot_bulbs.png"), load("slot_bulbs_b.png"), load("lever.png"), load("reel.png")
    K = 2
    W = 2 * (SLOT * K + 140)
    img = Image(W, SLOT * K + 40, (0.05, 0.05, 0.06, 1.0))
    for panel, ang in ((0, 0.0), (1, 60.0)):
        ox, oy = 20 + panel * (SLOT * K + 140), 20
        for (x0, y0, x1, y1) in windows():
            ww = x1 - x0
            ks = ww / 64.0 * K
            # the coin symbol (0..64 of the strip) centred in the window, the strip wrapping above it
            cy = oy + (y0 + y1) / 2 * K
            for off in (-1, 0, 1):
                place(img, rl, ox + x0 * K, cy - 32 * ks + off * 512 * ks, 0, 0, 0, 0, ks,
                      clip=(ox + x0 * K, oy + y0 * K, ox + x1 * K, oy + y1 * K))
        place(img, sl, ox, oy, 0, 0, 0, 0, K)
        place(img, sb, ox, oy, 0, 0, 0, 0, K, add=True)
        place(img, sbb, ox, oy, 0, 0, 0, 0, K, add=True)
        lk = 0.55 * K
        place(img, lv, ox + PIVOT[0] * SLOT * K, oy + PIVOT[1] * SLOT * K, 0, 0, LEVER_HUB[0] * 64, LEVER_HUB[1] * 256, lk,
              ang=ang)
    save_preview(img, "slot_big.png")


def rocket_big():
    rk, fl = load("rocket.png"), load("flame.png")
    K = 3
    img = Image(256 * K + 128 * K, 128 * K, (0.05, 0.05, 0.06, 1.0))
    for i in range(fl.w * fl.h):
        fl.r[i], fl.g[i], fl.b[i] = 1.0, 0.7, 0.3
    place(img, fl, RX1 * K - 6, RAX * K, 0, 0, 0, 32, K * 0.9, add=True)
    place(img, rk, 0, 0, 0, 0, 0, 0, K)
    save_preview(img, "rocket_big.png")


def coins_big():
    c = load("coin.png")
    K = 3
    img = Image(256 * K, 64 * K + 64 * K, (0.05, 0.05, 0.06, 1.0))
    place(img, c, 0, 0, 0, 0, 0, 0, K)
    rl = load("reel.png")
    # the reel's symbols under it, at 40 units (the size they are seen at), side by side
    for k in range(8):
        place(img, rl, k * 96 + 8, 64 * K + 20, 0, 0, 0, k * 64, 40.0 / 64.0 * 2, crop=(0, k * 64, 64, k * 64 + 64))
    save_preview(img, "coins_big.png")


# --- Body (body.png) ------------------------------------------------------------------------------------------------
# 256 x 256, opaque, tiled both ways: blackened scrap-iron plates (128 x 64, every other row shifted half a plate), their
# seams a faint groove, a rivet at each plate's corners only, a hammered grain and a faint oily sheen (a slick of green
# and violet barely there); rescaled to BODY_MEAN, so items read over it.

PLATE_W, PLATE_H = 128, 64


def plate_at(x, y):
    """(distance to the nearest seam, the plate's id, its corners) at (x, y), repeating over 256. The grid is offset by
    32 both ways, so no seam runs along the file's edges."""
    row = int(math.floor((y - 32.0) / PLATE_H))
    shift = 32.0 + ((PLATE_W / 2) if row % 2 else 0.0)
    col = int(math.floor((x - shift) / PLATE_W))
    x0 = col * PLATE_W + shift
    y0 = row * PLATE_H + 32.0
    d = min(x - x0, x0 + PLATE_W - x, y - y0, y0 + PLATE_H - y)
    return d, (row % 4, col % 2), (x0, y0)


def body():
    s = 256
    ham = Noise(82001, 64, 64)
    broad = Noise(82002, 4, 4)
    oil = Noise(82003, 8, 8)
    stain = Noise(82004, 16, 16)
    rng = random.Random(82005)
    tones = {}
    H = [0.0] * (s * s)
    T = [0.0] * (s * s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            d, pid, (x0, y0) = plate_at(X, Y)
            if pid not in tones:
                tones[pid] = rng.uniform(-0.05, 0.05)
            z = 0.6 * smoothstep(0.0, 2.6, d) + 0.18 * ham.fbm(X / 4.0, Y / 4.0, 2) * smoothstep(1.0, 3.0, d)
            # rivets at the four corners, 6 in from each
            for cx in (x0 + 6.0, x0 + PLATE_W - 6.0):
                for cy in (y0 + 6.0, y0 + PLATE_H - 6.0):
                    r = math.hypot(X - cx, Y - cy)
                    if r < 2.6:
                        z = max(z, 0.6 + 1.1 * math.sqrt(1 - (r / 2.6) ** 2))
            H[y * s + x] = z
            T[y * s + x] = (tones[pid] + 0.05 * broad.fbm(X / 64, Y / 64, 2) - 0.06 * clamp(stain.fbm(X / 16, Y / 16, 3) - 0.1)
                            - 0.07 * (1 - smoothstep(0.0, 1.6, d)))
    base = []
    for y in range(s):
        for x in range(s):
            gx = (H[y * s + (x + 1) % s] - H[y * s + (x - 1) % s]) * 0.5
            gy = (H[((y + 1) % s) * s + x] - H[((y - 1) % s) * s + x]) * 0.5
            n = norm3(-gx * 1.1, -gy * 1.1, 1.0)
            t = 0.55 + (dot_l(n) - LIGHT[2]) * 0.6 + T[y * s + x]
            col = ramp(IRON, t)
            sp = 0.06 * dot_h(n) ** 18
            col = (col[0] + sp, col[1] + sp, col[2] + sp)
            o = oil.fbm((x + 0.5) / 32, (y + 0.5) / 32, 2)
            sheen = 0.035 * clamp(abs(o) * 2.0 - 0.3)
            col = mix(col, (0.3, 0.55, 0.45) if o > 0 else (0.45, 0.3, 0.6), sheen)
            base.append(col)
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / (s * s))
        chans[c][:] = [b[c] * k for b in base]
    return img.save("body.png")


# --- The frame (frame.png, frame_outer.png, neon_side.png) ------------------------------------------------------------
# frame.png 64 x 256, tiled down every 256, straddling the bag's inner edge (the file's middle): a riveted iron girder
# strap (x 6 to 34: two raised flanges with rivets every 32, a sunk channel between them holding a thin neon tube of pale
# glass, x 17 to 23, centre 20), and on the body's side a polished brass pipe (centre 45) clamped every 64 by iron bands with a hex
# bolt. frame_outer.png the outer side's own drawing (shapes mirrored, the light not). neon_side.png the tube's glow alone
# (white, soft, the same canvas), for ADD: the theme makes it buzz; neon_side_outer.png the same for frame_outer.png (its
# tube at x 44).

NEON_X = 20.0


def frame_art(right):
    w, h = 64, 256
    c = Ctx(w, h, right)
    gn = Noise(82101, 16, 64)
    g = Forge()
    g.shape(lambda x, y: sd_box(x, y, 20.0, 128.0, 14.0, 400.0), (6, -80, 34, 336), bevel=1.5, top=1.0,
            bump=lambda x, y: 0.25 * gn.fbm(x / 3, y / 3, 2))
    for fx in (8.5, 31.5):
        g.shape(lambda x, y, fx=fx: sd_box(x, y, fx, 128.0, 2.6, 400.0), (fx - 3, -80, fx + 3, 336), bevel=1.6, top=1.8, z=1.0)
    for k in range(-1, 10):
        for fx in (8.5, 31.5):
            g.dome(fx, 16.0 + 32.0 * k, 1.9, 2.4)
    g.tile(None, 256)
    c.draw(g, IRON, tone=lambda x, y: 0.06 * gn.fbm(x / 6, y / 12, 2) + 0.05, shade=0.6, offset=(1.2, 1.6), blur=1.0,
           spec=0.45, gloss=26, gain=1.2)
    # the channel's floor darker; the glass tube in it
    c.tint(lambda x, y: rect_in(x, y, 11.6, -10.0, 28.4, 266.0, 0.0), (0.02, 0.02, 0.025), 0.7, ref=0.4, floor=0.2)
    t = Forge()
    t.bar([(NEON_X, -20.0), (NEON_X, 276.0)], 2.6, 2.6, 1.0)
    t.build(w, h)
    c.draw(t, [(0.0, (0.25, 0.08, 0.16)), (0.3, (0.55, 0.25, 0.4)), (0.55, (0.85, 0.6, 0.72)), (0.8, (0.98, 0.86, 0.92)),
               (1.0, (1.0, 1.0, 1.0))], shade=0.4, offset=(0.6, 0.8), blur=0.6, spec=0.9, gloss=40)
    # tube clips every 64
    cl = Forge()
    for k in range(-1, 6):
        cy = 32.0 + 64.0 * k
        cl.shape(lambda x, y, cy=cy: sd_box(x, y, NEON_X, cy, 6.5, 2.0, 0.8), (NEON_X - 7, cy - 3, NEON_X + 7, cy + 3), bevel=1.2,
                 top=1.4, z=3.4)
    cl.tile(None, 256)
    c.draw(cl, CHROME, shade=0.5, offset=(0.6, 0.9), blur=0.6, spec=0.9, gloss=40)
    # the brass pipe on the body's side, its clamps
    pp = Forge()
    pp.bar([(45.0, -20.0), (45.0, 276.0)], 4.6, 4.6, 0.5)
    pp.tile(None, 256)
    c.draw(pp, BRASS, shade=0.6, offset=(1.2, 1.6), blur=1.0, spec=0.8, gloss=34, gain=1.25)
    c.tint(lambda x, y: math.exp(-((x - 43.4) / 0.9) ** 2) * (1 - smoothstep(4.0, 4.6, abs(x - 45.0))), (1.0, 0.97, 0.85), 0.45,
           ref=0.5, floor=0.6)
    bd = Forge()
    for k in range(-1, 6):
        cy = 64.0 * k + 8.0
        bd.shape(lambda x, y, cy=cy: sd_box(x, y, 45.0, cy, 6.4, 3.0, 1.0), (38, cy - 4, 52, cy + 4), bevel=1.6, top=1.8, z=4.6)
        bd.dome(45.0, cy, 1.7, 6.8)
    bd.tile(None, 256)
    c.draw(bd, IRONL, shade=0.55, offset=(0.8, 1.1), blur=0.7, spec=0.5, gloss=26)
    return c.img


def frame():
    frame_art(False).save("frame.png")
    return frame_art(True).save("frame_outer.png")


def neon_art(cx):
    w, h = 64, 256
    img = white(w, h)
    for y in range(h):
        for x in range(w):
            d = abs(x + 0.5 - cx)
            a = cover(d - 1.6, 0.8) + 0.55 * math.exp(-(d / 4.0) ** 2) + 0.18 * math.exp(-(d / 9.0) ** 2)
            img.a[y * w + x] = clamp(a) * (1 - smoothstep(16.0, 19.5, d))
    return img


def neon_side():
    neon_art(NEON_X).save("neon_side.png")
    return neon_art(64.0 - NEON_X).save("neon_side_outer.png")


# --- Top, bulbs and base (top.png, bulbs.png, bulbs_b.png, base.png) ----------------------------------------------------
# top.png 256 x 64, tiled across: a casino marquee rail along the bag's top: gold trim, a band of iron with a red enamel
# panel, eight round bulbs to a tile (x 16 + 32k, y 22; drawn unlit and warm) in chrome sockets, a gold trim under it;
# clear below y 44. bulbs.png the even bulbs' light alone, bulbs_b.png the odd ones' (white, for ADD): two pieces out of
# step make a chase. base.png 256 x 32: an iron rail, gold trims, a band of yellow and black hazard stripes, rivets.

TOP_BULBS = [(16.0 + 32.0 * k, 22.0) for k in range(8)]


def top():
    w, h = 256, 64
    c = Ctx(w, h)
    gn = Noise(82201, 64, 16)
    b = Forge()
    b.shape(lambda x, y: sd_box(x, y, 128.0, 22.0, 400.0, 16.5), (-80, 5, 336, 39), bevel=2.0, top=1.4,
            bump=lambda x, y: 0.2 * gn.fbm(x / 3, y / 3, 2))
    b.tile(256)
    c.draw(b, IRON, shade=0.6, offset=(1.0, 1.8), blur=1.2, spec=0.45, gloss=26, tone=lambda x, y: 0.04)
    r = Forge()
    r.shape(lambda x, y: sd_box(x, y, 128.0, 22.0, 400.0, 10.0, 1.5), (-80, 12, 336, 32), bevel=1.4, top=1.0, z=1.0)
    r.tile(256)
    c.draw(r, RED, shade=0.4, offset=(0.6, 1.0), blur=0.7, spec=0.6, gloss=30, tone=lambda x, y: -0.06)
    gt = Forge()
    gt.bar([(-10.0, 6.0), (266.0, 6.0)], 1.9, 1.9, 2.0)
    gt.bar([(-10.0, 38.5), (266.0, 38.5)], 2.2, 2.2, 2.0)
    gt.tile(256)
    c.draw(gt, GOLD, shade=0.5, offset=(0.6, 1.2), blur=0.7, spec=0.85, gloss=30)
    rv = Forge()
    for (bx, by) in TOP_BULBS:
        rv.dome(bx + 16.0, by, 1.5, 2.6)
    rv.tile(256)
    c.draw(rv, GOLD, shade=0.45, offset=(0.4, 0.7), blur=0.4, spec=0.9, gloss=30)
    so = Forge()
    for (bx, by) in TOP_BULBS:
        so.dome(bx, by, 7.6, 1.6)
    so.tile(256)
    c.draw(so, CHROME, shade=0.55, offset=(0.8, 1.2), blur=0.8, spec=0.9, gloss=40, gain=1.25)
    bl = Forge()
    for (bx, by) in TOP_BULBS:
        bl.dome(bx, by, 5.2, 4.0)
    bl.tile(256)
    c.draw(bl, [(0.0, (0.3, 0.18, 0.06)), (0.3, (0.6, 0.42, 0.18)), (0.55, (0.86, 0.7, 0.42)), (0.8, (0.98, 0.9, 0.7)),
                (1.0, (1.0, 1.0, 0.95))], shade=0.2, offset=(0.4, 0.6), blur=0.4, spec=1.0, gloss=40)
    return c.img.save("top.png")


def bulbs_layer(name, parity):
    w, h = 256, 64
    img = white(w, h)
    for k, (bx, by) in enumerate(TOP_BULBS):
        if k % 2 != parity:
            continue
        for sx in (-256.0, 0.0, 256.0):
            cx = bx + sx
            for y in range(h):
                for x in range(max(0, int(cx - 20)), min(w, int(cx + 21))):
                    d = math.hypot(x + 0.5 - cx, y + 0.5 - by)
                    a = cover(d - 4.4, 0.9) + 0.5 * math.exp(-(d / 7.0) ** 2) + 0.16 * math.exp(-(d / 13.0) ** 2)
                    a = clamp(a) * (1 - smoothstep(18.0, 21.0, d))
                    i = y * w + x
                    img.a[i] = max(img.a[i], a)
    return img.save(name)


def bulbs():
    return bulbs_layer("bulbs.png", 0)


def bulbs_b():
    return bulbs_layer("bulbs_b.png", 1)


def base():
    w, h = 256, 32
    c = Ctx(w, h)
    gn = Noise(82301, 64, 8)
    b = Forge()
    b.shape(lambda x, y: sd_box(x, y, 128.0, 16.0, 400.0, 11.5), (-80, 4, 336, 28), bevel=2.0, top=1.4,
            bump=lambda x, y: 0.2 * gn.fbm(x / 3, y / 3, 2))
    b.tile(256)
    c.draw(b, IRON, shade=0.6, offset=(1.0, 1.6), blur=1.0, spec=0.45, gloss=26, tone=lambda x, y: 0.04)
    hz = lambda x, y: rect_in(x, y, -10.0, 11.5, 266.0, 20.5, 0.0)
    c.tint(lambda x, y: hz(x, y), (0.03, 0.03, 0.03), 0.9, ref=0.3, floor=0.4)
    c.tint(lambda x, y: hz(x, y) * stripe(x, y, 16.0), (0.98, 0.8, 0.1), 0.95, ref=0.2)
    gt = Forge()
    gt.bar([(-10.0, 5.5), (266.0, 5.5)], 1.6, 1.6, 2.0)
    gt.bar([(-10.0, 26.0), (266.0, 26.0)], 1.8, 1.8, 2.0)
    gt.tile(256)
    c.draw(gt, GOLD, shade=0.5, offset=(0.5, 1.0), blur=0.6, spec=0.85, gloss=30)
    rv = Forge()
    for k in range(8):
        rv.dome(16.0 + 32.0 * k, 9.0, 1.1, 1.6)
        rv.dome(16.0 + 32.0 * k, 23.0, 1.1, 1.6)
    rv.tile(256)
    c.draw(rv, IRONL, shade=0.4, offset=(0.4, 0.6), blur=0.4, spec=0.6, gloss=26)
    return c.img.save("base.png")


# --- Corners (corner_tl/tr/bl/br.png) ------------------------------------------------------------------------------------
# 64 x 64: a SOLID riveted bracket (the file's 10 to 54 square fully opaque): a bevelled iron plate, a polished gold cap
# over its outer corner, four rivets; each its own centrepiece: a hex bolt head (top left), a small cog (top right), a cog
# of eight teeth on a washer (bottom left), a domed hex nut (bottom right). Drawn for the top left and mirrored for each
# corner (shapes, not light), each with its own grain.

CORNER_LO, CORNER_HI = 10.0, 54.0


def hex_pts(cx, cy, r, a0=0.0):
    return [(cx + r * math.cos(math.radians(a0 + 60 * i)), cy + r * math.sin(math.radians(a0 + 60 * i))) for i in range(6)]


def corners():
    s, cc, hw = 64, 32.0, (CORNER_HI - CORNER_LO) / 2
    for idx, (name, sx, sy) in enumerate((("corner_tl.png", -1, -1), ("corner_tr.png", 1, -1), ("corner_bl.png", -1, 1),
                                          ("corner_br.png", 1, 1))):
        seed = 82401 + idx * 7
        flipx, flipy = sx > 0, sy > 0

        def mp(x, y, flipx=flipx, flipy=flipy):
            return (s - x if flipx else x), (s - y if flipy else y)

        img = Image(s, s)
        gn = Noise(seed, 16, 16)
        p = Forge()
        p.shape(lambda x, y: sd_box(x, y, cc, cc, hw, hw, 3.0), (CORNER_LO, CORNER_LO, CORNER_HI, CORNER_HI), bevel=3.0,
                top=1.8, bump=lambda x, y: 0.3 * gn.fbm(x / 3, y / 3, 2))
        p.build(s, s)
        p.draw(img, IRON, shade=0.65, offset=(1.3, 1.8), blur=1.1, spec=0.45, gloss=26, gain=1.15,
               tone=lambda x, y: 0.08 + 0.05 * gn.fbm(x / 8, y / 8, 2), mapping=mp)
        cap = poly([(CORNER_LO + 1.0, CORNER_LO + 1.0), (CORNER_LO + 27.0, CORNER_LO + 1.0), (CORNER_LO + 1.0, CORNER_LO + 27.0)])
        g = Forge()
        g.shape(lambda x, y: max(cap[0](x, y), sd_box(x, y, cc, cc, hw - 1.0, hw - 1.0, 3.0)), cap[1], bevel=2.6, top=2.0, z=1.6)
        g.build(s, s)
        g.draw(img, GOLD, shade=0.5, offset=(0.8, 1.2), blur=0.7, spec=0.9, gloss=30, gain=1.2, mapping=mp)
        rv = Forge()
        for (rx, ry) in ((CORNER_LO + 26.0, CORNER_LO + 5.5), (CORNER_LO + 5.5, CORNER_LO + 26.0),
                         (CORNER_HI - 5.5, CORNER_HI - 5.5), (CORNER_HI - 5.5, CORNER_LO + 26.0), (CORNER_LO + 26.0, CORNER_HI - 5.5)):
            rv.dome(rx, ry, 2.1, 2.4)
        rv.dome(CORNER_LO + 7.5, CORNER_LO + 7.5, 2.3, 4.0)
        rv.build(s, s)
        rv.draw(img, IRONL if idx % 2 else GOLD, shade=0.45, offset=(0.5, 0.8), blur=0.5, spec=0.8, gloss=30, mapping=mp)
        ex, ey = 36.0, 36.0
        m = Forge()
        if idx == 0:
            hsd, hbox = poly(hex_pts(ex, ey, 8.6, 0.0))
            m.shape(lambda x, y: math.hypot(x - ex, y - ey) - 11.0, (ex - 11, ey - 11, ex + 11, ey + 11), bevel=1.2, top=1.0)
            m.shape(hsd, hbox, bevel=2.2, top=2.6, z=1.4)
            mat = CHROME
        elif idx == 1:
            m.shape(lambda x, y: gear_d(x, y, ex, ey, 7.5, 10, 2.6, hole=2.6), (ex - 11, ey - 11, ex + 11, ey + 11), bevel=1.6,
                    top=2.2, z=1.0)
            mat = BRASS
        elif idx == 2:
            m.dome(ex, ey, 10.8, 0.0)
            m.shape(lambda x, y: gear_d(x, y, ex, ey, 6.8, 8, 2.6, hole=2.4, phase=0.3), (ex - 10, ey - 10, ex + 10, ey + 10),
                    bevel=1.4, top=2.0, z=8.0)
            mat = BRASS
        else:
            hsd, hbox = poly(hex_pts(ex, ey, 9.5, 15.0))
            m.shape(hsd, hbox, bevel=2.4, top=2.6, z=1.0)
            m.dome(ex, ey, 5.6, 3.0)
            mat = CHROME
        m.build(s, s)
        m.draw(img, mat, shade=0.55, offset=(0.9, 1.3), blur=0.7, spec=0.9, gloss=36, gain=1.25, mapping=mp)
        img.save(name)


# --- Emblem and glow (crest.png, glow.png) --------------------------------------------------------------------------
# crest.png 128 x 128: this theme's own emblem: a big polished gold coin (centre (64, 64), 112 across), its rim milled, a
# band of red enamel set with a ring of gold rivets, the field struck with a crossed wrench and rocket.

def crest():
    s = 128
    cx, cy, R = 64.0, 64.0, 56.0
    img = Image(s, s)
    cn = Forge()

    def coin_d(x, y):
        return math.hypot(x - cx, y - cy) - R

    def mill(x, y):
        rr = math.hypot(x - cx, y - cy)
        if rr < R - 6.0:
            return 0.0
        return 0.45 * (0.5 + 0.5 * math.cos(math.atan2(y - cy, x - cx) * 72))

    cn.shape(coin_d, (cx - R, cy - R, cx + R, cy + R), bevel=6.0, top=4.0, bump=mill)
    cn.build(s, s)
    cn.draw(img, GOLD, shade=0.7, offset=(1.6, 2.2), blur=1.5, spec=0.9, gloss=30, gain=1.2)
    band = Forge()
    band.shape(lambda x, y: abs(math.hypot(x - cx, y - cy) - 44.5) - 5.2, (cx - 50, cy - 50, cx + 50, cy + 50), bevel=1.4,
               top=1.2, z=3.4)
    band.build(s, s)
    band.draw(img, RED, shade=0.4, offset=(0.6, 0.9), blur=0.6, spec=0.7, gloss=30, tone=lambda x, y: -0.05)
    rv = Forge()
    for k in range(16):
        a = math.radians(k * 22.5)
        rv.dome(cx + math.cos(a) * 44.5, cy + math.sin(a) * 44.5, 2.4, 5.0)
    rv.build(s, s)
    rv.draw(img, GOLD, shade=0.45, offset=(0.5, 0.8), blur=0.5, spec=0.95, gloss=30)
    field = Forge()
    field.shape(lambda x, y: math.hypot(x - cx, y - cy) - 39.0, (cx - 39, cy - 39, cx + 39, cy + 39), bevel=1.2, top=0.6, z=3.0)
    field.build(s, s)
    field.draw(img, GOLD, shade=0.5, offset=(0.6, 0.9), blur=0.6, spec=0.7, gloss=26,
               tone=lambda x, y: -0.06 + 0.12 * (1 - math.hypot(x - cx + 10, y - cy + 10) / 60.0))
    # the crossed wrench (top left to bottom right) and rocket (bottom left to top right), struck proud
    wr = Forge()
    a0, a1 = (cx - 22.0, cy - 22.0), (cx + 20.0, cy + 20.0)
    wr.bar([a0, a1], 3.6, 3.6, 4.0)
    jaw = lambda x, y: max(math.hypot(x - a1[0] - 3.0, y - a1[1] - 3.0) - 8.0,
                           -(sd_box(*local(x, y, a1[0] + 5.5, a1[1] + 5.5, 45.0), 0.0, 0.0, 3.0, 7.0)))
    wr.shape(jaw, (a1[0] - 7, a1[1] - 7, a1[0] + 13, a1[1] + 13), bevel=1.6, top=2.0, z=4.0)
    ring = lambda x, y: max(math.hypot(x - a0[0] + 2.0, y - a0[1] + 2.0) - 7.0, -(math.hypot(x - a0[0] + 2.0, y - a0[1] + 2.0) - 3.2))
    wr.shape(ring, (a0[0] - 11, a0[1] - 11, a0[0] + 7, a0[1] + 7), bevel=1.6, top=2.0, z=4.0)
    wr.build(s, s)
    wr.draw(img, CHROME, shade=0.55, offset=(0.8, 1.2), blur=0.7, spec=0.9, gloss=36, gain=1.25)
    rk = Forge()

    def rk_d(x, y):
        lx, ly = local(x, y, cx, cy, -45.0)
        body = sd_capsule(lx, ly, -16.0, 0.0, 12.0, 0.0, 6.0, 5.6)
        nose = sd_poly(lx, ly, [(10.0, -5.6), (24.0, 0.0), (10.0, 5.6)])
        fins = min(sd_poly(lx, ly, [(-20.0, -5.0), (-9.0, -5.0), (-22.0, -13.0)]),
                   sd_poly(lx, ly, [(-20.0, 5.0), (-9.0, 5.0), (-22.0, 13.0)]))
        return smin(smin(body, nose, 1.5), fins, 1.2)

    rk.shape(rk_d, (cx - 30, cy - 30, cx + 30, cy + 30), bevel=3.5, top=3.0, z=6.0)
    rk.build(s, s)
    rk.draw(img, RED, shade=0.6, offset=(1.0, 1.4), blur=0.8, spec=0.8, gloss=30, gain=1.2)
    tint_in(img, lambda x, y: cover(math.hypot(x - cx, y - cy) - 2.8, 0.7), (0.4, 0.8, 1.0), 0.95, ref=0.3,
            box=(cx - 5, cy - 5, cx + 5, cy + 5))
    glow_at(img, cx - 26.0, cy - 30.0, 3.0, 0.8, (1.0, 1.0, 0.9), cut=7.0)
    return img.save("crest.png")


def glow():
    s = 128
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 64, y + 0.5 - 64)
            img.a[y * s + x] = math.exp(-(d / 26.0) ** 2) * (1 - smoothstep(52.0, 62.0, d))
    return img.save("glow.png")


# --- The neon sign (sign.png, sign_glow.png) ----------------------------------------------------------------------------
# sign.png 128 x 128: a neon sign on a scrap pole: a black board in a chrome frame, riveted, held out from the girder on a
# rusty pipe (from the file's right edge, a strut under it, a bracket bolted on), and on the board a rocket drawn in a single run of glass tube (unlit, pale pink)
# climbing to the top right, its exhaust a squiggle, three little stars. No lettering (it is mirrored on the bank).
# sign_glow.png the tube's light alone (white, hot core and halo), on the same canvas, for ADD: it flickers.

def sign_tubes():
    cx, cy = 56.0, 53.0
    out = []

    def tr(pts, ang=-40.0):
        c, s_ = math.cos(math.radians(ang)), math.sin(math.radians(ang))
        return [(cx + px * c - py * s_, cy + px * s_ + py * c) for px, py in pts]

    body = [(-20.0, -7.0), (8.0, -7.0)] + bezier((8.0, -7.0), (16.0, -7.0), (24.0, -3.0), (30.0, 0.0), 8)[1:] + \
        bezier((30.0, 0.0), (24.0, 3.0), (16.0, 7.0), (8.0, 7.0), 8)[1:] + [(-20.0, 7.0), (-20.0, -7.0)]
    out.append(tr(body))
    out.append(tr([(-14.0, -7.0), (-24.0, -17.0), (-26.0, -7.0)]))
    out.append(tr([(-14.0, 7.0), (-24.0, 17.0), (-26.0, 7.0)]))
    out.append(tr(circle_pts(4.0, 0.0, 3.6, 18)))
    squig = [(-24.0 - 3.0 * k, 4.5 * math.sin(k * 1.6)) for k in range(0, 7)]
    out.append(tr(squig))
    for (sx, sy) in ((20.0, 78.0), (92.0, 32.0), (90.0, 76.0)):
        out.append([(sx - 4.0, sy), (sx + 4.0, sy)])
        out.append([(sx, sy - 4.0), (sx, sy + 4.0)])
    return out


def sign():
    s = 128
    img = Image(s, s)
    rn = Noise(82501, 16, 16)
    # the arm: a rusty pipe from the girder (the file's right edge) to the board, a strut under it, bolted brackets
    pl = Forge()
    pl.bar([(136.0, 36.0), (100.0, 36.0)], 3.4, 3.4, 0.0)
    pl.bar([(132.0, 64.0), (102.0, 82.0)], 2.4, 2.4, 0.0)
    pl.shape(lambda x, y: sd_rect(x, y, 118.0, 29.0, 124.0, 43.0, 1.0), (117, 28, 125, 44), bevel=1.4, top=1.8, z=3.4)
    pl.build(s, s)
    pl.draw(img, IRON, shade=0.55, offset=(1.0, 1.4), blur=0.9, spec=0.35, gloss=20, gain=1.2,
            tone=lambda x, y: 0.1 + 0.08 * rn.fbm(x / 4, y / 4, 2))
    tint_in(img, lambda x, y: clamp(rn.fbm(x / 5 + 3, y / 5, 3) * 2.0) * (1 if x > 104 else 0), (0.5, 0.24, 0.1), 0.55,
            ref=0.25)
    # the board: black lacquer in a chrome frame, rivets at its corners
    bd = Forge()
    bd.shape(lambda x, y: sd_rect(x, y, 4.0, 18.0, 108.0, 92.0, 5.0), (4, 18, 108, 92), bevel=3.0, top=2.4, z=1.0)
    bd.build(s, s)
    bd.draw(img, CHROME, shade=0.65, offset=(1.4, 2.0), blur=1.2, spec=0.9, gloss=40, gain=1.25)
    pn = Forge()
    pn.shape(lambda x, y: sd_rect(x, y, 8.0, 22.0, 104.0, 88.0, 3.0), (8, 22, 104, 88), bevel=1.0, top=0.4, z=2.6)
    pn.build(s, s)
    pn.draw(img, IRON, shade=0.0, spec=0.3, gloss=30, tone=lambda x, y: -0.3)
    rv = Forge()
    for (rx, ry) in ((12.0, 26.0), (100.0, 26.0), (12.0, 84.0), (100.0, 84.0)):
        rv.dome(rx, ry, 1.9, 3.4)
    rv.build(s, s)
    rv.draw(img, GOLD, shade=0.4, offset=(0.4, 0.7), blur=0.4, spec=0.9, gloss=30)
    # the glass tube, unlit: pale pink, a highlight down it; a little shadow on the board
    tb = Forge()
    for pts in sign_tubes():
        tb.bar(pts, 1.7, 1.7, 3.0)
    tb.build(s, s)
    tb.draw(img, [(0.0, (0.3, 0.1, 0.2)), (0.3, (0.6, 0.3, 0.45)), (0.55, (0.86, 0.62, 0.74)), (0.8, (0.98, 0.86, 0.92)),
                  (1.0, (1.0, 1.0, 1.0))], shade=0.6, offset=(1.2, 1.6), blur=0.9, spec=0.9, gloss=40)
    return img.save("sign.png")


def sign_glow():
    s = 128
    img = white(s, s)
    ln = Lines(margin=14.0)
    for pts in sign_tubes():
        ln.add(pts)
    ln.build(s, s)
    glow_paint(img, ln.dist, core=1.2, halo=3.8, halo_a=0.55)
    for y in range(s):
        for x in range(s):
            i = y * s + x
            # the board's own glow under the tube, faint and wide
            d = ln.dist(x + 0.5, y + 0.5)
            img.a[i] = max(img.a[i], 0.16 * math.exp(-(d / 10.0) ** 2) * (1 - smoothstep(0.0, 4.0, max(0.0, abs(y - 55) - 38))))
    return img.save("sign_glow.png")


# --- The coin stack (coins.png, coins_glint.png) -------------------------------------------------------------------------
# coins.png 64 x 128: a teetering stack of gold coins on the floor (its foot at y 124), leaning a little more the higher
# it goes, two coins fallen at its foot; coins_glint.png the glints on its rims (white): it pulses.

def coin_stack():
    out = []
    rng = random.Random(82601)
    y, lean = 113.0, 0.0
    for k in range(17):
        lean += 0.9 * (0.2 + k * 0.05) + rng.uniform(-0.6, 0.6)
        out.append((27.0 + lean, y))
        y -= 4.2
    return out


def coins():
    w, h = 64, 128
    img = Image(w, h)
    stack = coin_stack()
    R, E, T = 13.0, 4.0, 4.0
    # fallen coins at the foot first (behind)
    f = Forge()
    f.shape(lambda x, y: sd_ellipse(x, y, 12.0, 119.0, 9.0, 3.4), (2, 115, 22, 123), bevel=1.6, top=1.6)
    f.shape(lambda x, y: sd_ellipse(*local(x, y, 50.0, 112.0, -70.0), 0.0, 0.0, 9.5, 2.6), (40, 101, 60, 123), bevel=1.6,
            top=2.0)
    f.build(w, h)
    f.draw(img, GOLD, shade=0.55, offset=(1.0, 1.4), blur=0.9, spec=0.85, gloss=30)
    for k, (cx, cy) in enumerate(stack):
        m = Forge()
        side = lambda x, y, cx=cx, cy=cy: min(max(abs(x - cx) - R, max(y - cy - T, cy - y)),
                                             sd_ellipse(x, y, cx, cy + T, R, E))
        m.shape(side, (cx - R - 1, cy - E - 1, cx + R + 1, cy + T + E + 1), bevel=1.0, top=1.0,
                bump=lambda x, y, cx=cx: 0.25 * (0.5 + 0.5 * math.cos((x - cx) * 2.2)))
        m.shape(lambda x, y, cx=cx, cy=cy: sd_ellipse(x, y, cx, cy, R, E), (cx - R - 1, cy - E - 1, cx + R + 1, cy + E + 1),
                bevel=2.0, top=1.6, z=1.2)
        m.build(w, h)
        m.draw(img, GOLD, shade=0.5 if k == 0 else 0.3, offset=(0.8, 1.0), blur=0.7, spec=0.9, gloss=30, gain=1.2,
               tone=lambda x, y, cx=cx: 0.1 * (cx - x) / R - 0.05)
    return img.save("coins.png")


def coins_glint():
    w, h = 64, 128
    img = white(w, h)
    stack = coin_stack()
    pts = [(stack[-1][0] - 6.0, stack[-1][1] - 1.5), (stack[9][0] - 10.0, stack[9][1] + 2.0),
           (stack[4][0] - 9.0, stack[4][1] + 2.0), (12.0, 117.5)]
    for k, (gx, gy) in enumerate(pts):
        sz = 7.0 if k == 0 else 5.0
        for y in range(max(0, int(gy - 12)), min(h, int(gy + 13))):
            for x in range(max(0, int(gx - 12)), min(w, int(gx + 13))):
                X, Y = x + 0.5 - gx, y + 0.5 - gy
                d = math.hypot(X, Y)
                a = math.exp(-(abs(X) * abs(Y)) / (sz * 0.22)) * math.exp(-(d / sz) ** 2) + math.exp(-(d / 1.3) ** 2) \
                    + 0.15 * math.exp(-(d / 4.0) ** 2)
                i = y * w + x
                img.a[i] = max(img.a[i], clamp(a) * (1 - smoothstep(9.0, 11.5, d)))
    return img.save("coins_glint.png")


# --- The dynamite crate (crate.png, fuse.png) -----------------------------------------------------------------------------
# crate.png 64 x 64: a crate of planks with iron corner straps and a band of hazard stripes, four red sticks of dynamite
# poking out of its top, one fuse curling up to its tip at (47, 9); fuse.png the fuse's spark alone (white), the same
# canvas: it flickers.

FUSE_TIP = (47.0, 9.5)


def crate():
    w, h = 64, 64
    img = Image(w, h)
    # the sticks, behind the crate's front board
    st = Forge()
    for (sx, ang, ln) in ((19.0, -12.0, 20.0), (28.0, -4.0, 23.0), (37.0, 5.0, 21.0), (45.0, 14.0, 18.0)):
        top_y = 36.0 - ln
        lx_c, ly_c = sx, (top_y + 40.0) / 2

        def stick(x, y, lx_c=lx_c, ly_c=ly_c, ang=ang, ln=ln):
            u, v = local(x, y, lx_c, ly_c, ang)
            return sd_box(u, v, 0.0, 0.0, 3.6, (40.0 - (36.0 - ln)) / 2, 1.6)

        st.shape(stick, (sx - 9, top_y - 3, sx + 9, 42), bevel=3.0, top=2.4)
    st.build(w, h)
    st.draw(img, RED, shade=0.6, offset=(1.0, 1.4), blur=0.8, spec=0.6, gloss=26, gain=1.2)
    fz = Forge()
    fz.bar(bezier((37.5, 15.5), (38.0, 9.0), (44.0, 14.0), FUSE_TIP, 12), 0.95, 0.85, 3.0)
    fz.build(w, h)
    fz.draw(img, TIMBER, shade=0.4, offset=(0.4, 0.6), blur=0.4, spec=0.3, gloss=16, tone=lambda x, y: 0.15)
    # the crate: planks, straps, a hazard band
    tone, bump = wood_tone(82701, w, h, 8.0, 3.0)
    cr = Forge()
    for k in range(3):
        y0 = 28.0 + k * 10.4
        cr.shape(lambda x, y, y0=y0: sd_rect(x, y, 6.0, y0, 58.0, y0 + 10.0, 1.0), (6, y0, 58, y0 + 10), bevel=2.0, top=1.6,
                 bump=lambda x, y: bump(y, x) * 0.6)
    cr.build(w, h)
    cr.draw(img, TIMBER, shade=0.65, offset=(1.2, 1.6), blur=1.0, spec=0.2, gloss=14, gain=1.1, tone=lambda x, y: tone(y, x))
    c = Ctx(w, h)
    c.img = img
    c.tint(lambda x, y: rect_in(x, y, 12.0, 39.5, 52.0, 47.0, 0.4), (0.03, 0.03, 0.03), 0.9, ref=0.3, floor=0.4)
    c.tint(lambda x, y: rect_in(x, y, 12.0, 39.5, 52.0, 47.0, 0.4) * stripe(x, y, 8.0), (0.98, 0.8, 0.1), 0.95, ref=0.25)
    sp = Forge()
    for x0 in (6.0, 52.0):
        sp.shape(lambda x, y, x0=x0: sd_rect(x, y, x0, 27.0, x0 + 6.0, 60.0, 1.0), (x0, 26, x0 + 6, 60), bevel=1.4, top=1.6,
                 z=1.6)
        for ry in (31.0, 43.5, 56.0):
            sp.dome(x0 + 3.0, ry, 1.2, 3.0)
    sp.build(w, h)
    sp.draw(img, IRONL, shade=0.55, offset=(0.8, 1.2), blur=0.7, spec=0.5, gloss=26)
    return img.save("crate.png")


def fuse():
    s = 64
    img = white(s, s)
    gx, gy = FUSE_TIP
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5 - gx, y + 0.5 - gy
            d = math.hypot(X, Y)
            rays = math.exp(-(abs(X) * abs(Y)) / 1.6) * math.exp(-(d / 6.5) ** 2)
            dg = 0.6 * math.exp(-(abs(X + Y) * abs(X - Y)) / 2.4) * math.exp(-(d / 4.5) ** 2)
            a = rays + dg + math.exp(-(d / 1.6) ** 2) + 0.3 * math.exp(-(d / 3.5) ** 2)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(7.0, 9.0, d))
    return img.save("fuse.png")


# --- Lights (mote.png, glint.png, ember.png, spark.png, flash.png, ring.png, smoke.png) ----------------------------------

def mote():
    s = 32
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 16, y + 0.5 - 16)
            a = math.exp(-(d / 2.8) ** 2) + 0.45 * math.exp(-(d / 7.0) ** 2)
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


def spark():
    return star(32, 11.0, 1.8, (0.18, 5.5), rays=1.0, diag=0.2).save("spark.png")


def ember():
    s = 32
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 16, y + 0.5 - 16)
            a = cover(d - 1.6, 0.9) + 0.55 * math.exp(-(d / 3.4) ** 2) + 0.22 * math.exp(-(d / 7.5) ** 2)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(12.5, 15.0, d))
    return img.save("ember.png")


def flash():
    """flash.png 128 x 128 white: a blast's flash, a hot round core, a soft bloom and eight short rays, clear at its edges."""
    s = 128
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5 - 64, y + 0.5 - 64
            d = math.hypot(X, Y)
            a = math.atan2(Y, X)
            rays = 0.35 * (0.5 + 0.5 * math.cos(a * 8)) ** 6 * math.exp(-(d / 40.0) ** 2)
            v = math.exp(-(d / 14.0) ** 2) + 0.5 * math.exp(-(d / 30.0) ** 2) + rays
            img.a[y * s + x] = clamp(v) * (1 - smoothstep(54.0, 62.0, d))
    return img.save("flash.png")


def ring():
    """ring.png 256 x 256 white: a shock ring (radius 108, a sharp leading edge outside, a soft wake inside)."""
    s = 256
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 128, y + 0.5 - 128)
            e = d - 108.0
            v = math.exp(-(e / 2.6) ** 2) if e > 0 else math.exp(-(e / 9.0) ** 2) * 0.9 + 0.1 * math.exp(-(e / 2.0) ** 2)
            img.a[y * s + x] = clamp(v) * (1 - smoothstep(118.0, 126.0, d))
    return img.save("ring.png")


def smoke():
    """smoke.png 128 x 128 white: an irregular puff of black fumes: round lumps of different sizes clustered off the centre
    (a big one low and left, smaller ones piled up and to the right), each a soft-edged billow, their edges rolled by noise,
    the whole faded fully to nothing by 54 from the middle. Its shading is in the alpha (white, so the engine tints it):
    each lump thinner on its top left, where it faces the light, and denser on its lower right."""
    s = 128
    img = white(s, s)
    lumps = [(52.0, 74.0, 19.0), (73.0, 70.0, 14.0), (62.0, 54.0, 15.0), (80.0, 52.0, 9.5), (42.0, 58.0, 10.0),
             (69.0, 38.0, 9.0), (88.0, 66.0, 7.0), (35.0, 76.0, 8.0), (57.0, 88.0, 9.0), (77.0, 85.0, 7.5)]
    nz = Noise(82812, 16, 16)
    wz = Noise(82813, 16, 16)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            ex = 3.0 * wz.fbm(X / 10.0, Y / 10.0, 2)
            keep = 1.0
            for (lx, ly, lr) in lumps:
                d = math.hypot(X - lx, Y - ly) + ex
                if d > lr * 1.6:
                    continue
                body = 1 - smoothstep(lr * 0.2, lr * 1.4, d)
                # lit from the top left: a little thinner on that side of the lump
                lean = ((X - lx) * LIGHT[0] + (Y - ly) * LIGHT[1]) / lr
                keep *= 1 - 0.7 * body * (1 - 0.12 * clamp(lean, -1.0, 1.0))
            v = 1 - keep
            v *= 0.8 + 0.3 * nz.fbm(X / 9.0, Y / 9.0, 3)
            r = math.hypot(X - 64.0, Y - 64.0)
            img.a[y * s + x] = clamp(v * 0.9) * (1 - smoothstep(46.0, 54.0, r))
    return img.save("smoke.png")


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
    gr = Noise(82901, 32, 8)
    for name, sel in (("tab.png", False), ("tab_selected.png", True)):
        if sel:
            img = plate(RED, TAB_OUTER, tone=lambda x, y: -0.32 - 0.05 * (y - 16) / 16 + 0.03 * gr.fbm(x / 8, y / 8, 2),
                        rim=GOLD, rim_w=2.4, bevel=2.4, spec=0.5)
            tint_in(img, lambda x, y: cover(abs(y - 25.0) - 1.3, 0.6) * (1 - smoothstep(116.0, 124.0, x)) * smoothstep(16.0, 20.0, x),
                    (1.0, 0.55, 0.82), 1.0, ref=0.08, floor=1.0)
        else:
            img = plate(IRON, TAB_OUTER, tone=lambda x, y: 0.02 - 0.06 * (y - 16) / 16 + 0.05 * gr.fbm(x / 8, y / 8, 2),
                        rim=BRASS, rim_w=1.3, bevel=2.2)
        rv = Forge()
        rv.dome(8.0, 16.0, 2.6, 2.0)
        for k in range(14):
            px_ = 22.0 + k * 7.5
            if not sel:
                rv.dome(px_, 27.0, 0.9, 1.6)
        rv.build(128, 32)
        rv.draw(img, GOLD, shade=0.45, offset=(0.4, 0.6), blur=0.4, spec=0.9, gloss=28)
        img.save(name)


BUTTON_OUTER = convex_sdf([(0.5, 8.0), (8.0, 0.5), (120.0, 0.5), (127.5, 8.0), (127.5, 24.0), (120.0, 31.5),
                           (8.0, 31.5), (0.5, 24.0)])[0]


def buttons():
    def rows(y):
        return -0.1 * (y - 16) / 16 + 0.05 * smoothstep(13.0, 12.0, y)

    for name, material, lift, rim, rim_w in (("button.png", BRASS, -0.22, GOLD, 2.0),
                                             ("button_plain.png", IRON, 0.02, BRASS, 1.4),
                                             ("button_danger.png", RED, -0.25, GOLD, 1.8)):
        img = plate(material, BUTTON_OUTER, tone=lambda x, y, lift=lift: rows(y) + lift, rim=rim, rim_w=rim_w,
                    dark_bevel=0.4, spec=0.45)
        g = Forge()
        for cx in (6.2, 121.8):
            g.dome(cx, 16.0, 2.3, 1.0)
        g.build(128, 32)
        g.draw(img, CHROME if name != "button_plain.png" else GOLD, shade=0.45, offset=(0.4, 0.6), blur=0.5, spec=0.8, gloss=30)
        img.save(name)


def line():
    w, h = 64, 16
    img = white(w, h)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            d = abs(Y - 8.0)
            a = cover(d - 0.9, 0.6) + 0.4 * math.exp(-(d / 2.2) ** 2)
            for c in (16.0, 48.0):
                dd = math.hypot(X - c, Y - 8.0)
                a += cover(dd - 2.6, 0.7) + 0.4 * math.exp(-(dd / 3.4) ** 2)
            img.a[y * w + x] = clamp(a)
    return img.save("line.png")


def edge():
    w, h = 64, 16
    img = white(w, h)
    n1, n2 = Noise(83101, 16, 4), Noise(83102, 32, 8)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            depth = 5.0 + 4.0 * n1.fbm(X / 4, 0.5, 2)
            a = clamp(1 - Y / depth) ** 1.4 * (0.8 + 0.2 * n2.fbm(X / 2, Y / 2, 2))
            a += 0.25 * math.exp(-(Y / (depth * 1.4)) ** 2)
            img.a[y * w + x] = clamp(a) * (1 - smoothstep(10.0, 15.5, Y))
    return img.save("edge.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "frame.png": (64, 256), "frame_outer.png": (64, 256), "neon_side.png": (64, 256),
         "neon_side_outer.png": (64, 256), "top.png": (256, 64), "bulbs.png": (256, 64), "bulbs_b.png": (256, 64),
         "base.png": (256, 32), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64), "corner_bl.png": (64, 64),
         "corner_br.png": (64, 64), "crest.png": (128, 128), "glow.png": (128, 128), "sign.png": (128, 128),
         "sign_glow.png": (128, 128), "coins.png": (64, 128), "coins_glint.png": (64, 128), "crate.png": (64, 64),
         "fuse.png": (64, 64), "mote.png": (32, 32), "glint.png": (32, 32), "ember.png": (32, 32), "spark.png": (32, 32),
         "tab.png": (128, 32), "tab_selected.png": (128, 32), "button.png": (128, 32), "button_plain.png": (128, 32),
         "button_danger.png": (128, 32), "edge.png": (64, 16), "line.png": (64, 16), "slot.png": (256, 256),
         "slot_bulbs.png": (256, 256), "slot_bulbs_b.png": (256, 256), "lever.png": (64, 256), "reel.png": (64, 512),
         "reel_blur.png": (64, 512), "coin.png": (256, 64), "rocket.png": (256, 128), "flame.png": (128, 64),
         "flash.png": (128, 128), "ring.png": (256, 256), "smoke.png": (128, 128)}

WHITE = ["glow.png", "neon_side.png", "neon_side_outer.png", "bulbs.png", "bulbs_b.png", "sign_glow.png",
         "coins_glint.png", "fuse.png", "mote.png", "glint.png", "ember.png", "spark.png", "edge.png", "line.png",
         "flame.png", "flash.png", "ring.png", "smoke.png"]


def report(label, good):
    print("  %s%s" % (label, "" if good else "  <-- FAILS"))
    return good


def check_engine():
    ok = True
    # slot.png: every window a clean hole (alpha 0 inside), a solid frame 3 round it (the reels' crop hides under it)
    w, h, px = read_rgba("slot.png")
    for k, (x0, y0, x1, y1) in enumerate(windows()):
        inside = max(px[y * w + x][3] for y in range(int(y0), int(y1) + 1) for x in range(int(x0), int(x1) + 1)
                     if holes_d(x + 0.5, y + 0.5) < -0.5)
        ring = [px[y * w + x][3] for y in range(int(y0) - 3, int(y1) + 4) for x in range(int(x0) - 3, int(x1) + 4)
                if not (x0 - 1.0 <= x + 0.5 <= x1 + 1.0 and y0 - 1.0 <= y + 0.5 <= y1 + 1.0)]
        ok &= report("slot.png window %d: alpha inside %d (0), least alpha in the 3 round it %d (255)" % (
            k + 1, inside, min(ring)), inside == 0 and min(ring) == 255)
    ox0, oy0, ox1, oy1 = [v * SLOT for v in OUTLINE]
    cols = [x for x in range(w) if any(px[y * w + x][3] > 128 for y in range(h))]
    rows = [y for y in range(h) if any(px[y * w + x][3] > 128 for x in range(w))]
    body_cols = [x for x in range(w) if px[200 * w + x][3] > 128]
    ok &= report("slot.png cabinet x %d..%d (outline %.0f..%.0f; the lever's housing to %d), y %d..%d (%.0f..%.0f)" % (
        body_cols[0], body_cols[-1] + 1, ox0, ox1, cols[-1] + 1, rows[0], rows[-1] + 1, oy0, oy1),
        abs(cols[0] - ox0) <= 1.5 and abs(rows[0] - oy0) <= 1.5 and abs(rows[-1] + 1 - oy1) <= 1.5)
    pxp, pyp = int(PIVOT[0] * SLOT), int(PIVOT[1] * SLOT)
    ok &= report("slot.png the lever's housing under the pivot (alpha %d)" % px[pyp * w + pxp][3],
                 px[pyp * w + pxp][3] == 255)
    a = read_rgba("slot_bulbs.png")[2]
    b = read_rgba("slot_bulbs_b.png")[2]
    bl = slot_bulb_list()
    good = all(a[int(y) * w + int(x)][3] > 200 for k, (x, y, r) in enumerate(bl) if k % 2 == 0) and \
        all(b[int(y) * w + int(x)][3] > 200 for k, (x, y, r) in enumerate(bl) if k % 2 == 1) and \
        all(a[int(y) * w + int(x)][3] < 160 for k, (x, y, r) in enumerate(bl) if k % 2 == 1)
    ok &= report("slot_bulbs.png / slot_bulbs_b.png: the even bulbs lit on A, the odd on B (%d bulbs)" % len(bl), good)
    # lever.png: solid at the hub and the ball
    w, h, px = read_rgba("lever.png")
    hub = px[int(LEVER_HUB[1] * h) * w + int(LEVER_HUB[0] * w)][3]
    ball = px[int(LEVER_BALL[1] * h) * w + int(LEVER_BALL[0] * w)][3]
    ok &= report("lever.png solid at its hub (%d) and its ball (%d)" % (hub, ball), hub == 255 and ball == 255)
    # reel.png, reel_blur.png: opaque everywhere
    for name in ("reel.png", "reel_blur.png"):
        w, h, px = read_rgba(name)
        least = min(p[3] for p in px)
        ok &= report("%s opaque everywhere (least alpha %d)" % (name, least), least == 255)
    # coin.png: each pose holds something, clear 2 at its cell's edges
    w, h, px = read_rgba("coin.png")
    for k in range(4):
        x0 = 64 * k
        have = sum(px[y * w + x][3] for y in range(h) for x in range(x0, x0 + 64)) / 255
        edge_ = max(px[y * w + x][3] for y in range(h) for x in (x0, x0 + 1, x0 + 62, x0 + 63))
        edge_ = max(edge_, max(px[y * w + x][3] for x in range(x0, x0 + 64) for y in (0, 1, h - 2, h - 1)))
        ok &= report("coin.png pose %d: %d px drawn, edge alpha %d" % (k + 1, have, edge_), have > 150 and edge_ == 0)
    # rocket.png: inside nose..tail, its middle on the axis
    w, h, px = read_rgba("rocket.png")
    xs = [x for x in range(w) if any(px[y * w + x][3] > 128 for y in range(h))]
    ys = [y for y in range(h) if any(px[y * w + x][3] > 128 for x in range(w))]
    good = abs(xs[0] - ROCKET_NOSE * w) <= 1.5 and abs(xs[-1] + 1 - ROCKET_TAIL * w) <= 1.5 and \
        abs((ys[0] + ys[-1] + 1) / 2 - ROCKET_AXIS * h) <= 1.0 and check_edges("rocket.png")
    ok &= report("rocket.png drawn x %d..%d (nose %.1f, tail %.1f), y %d..%d (axis %.0f)" % (
        xs[0], xs[-1] + 1, ROCKET_NOSE * w, ROCKET_TAIL * w, ys[0], ys[-1] + 1, ROCKET_AXIS * h), good)
    w, h, px = read_rgba("flame.png")
    root = px[(h // 2) * w + 2][3]
    ok &= report("flame.png lit at its root (alpha %d at (2, %d))" % (root, h // 2), root > 200)
    return ok


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("frame.png", (False,)), ("frame_outer.png", (False,)),
                       ("neon_side.png", (False,)), ("neon_side_outer.png", (False,)), ("top.png", (True,)),
                       ("bulbs.png", (True,)), ("bulbs_b.png", (True,)), ("base.png", (True,)), ("line.png", (True,)),
                       ("edge.png", (True,)), ("reel.png", (False,)), ("reel_blur.png", (False,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "glow.png", "mote.png", "glint.png", "ember.png", "spark.png", "corner_tl.png",
                 "corner_tr.png", "corner_bl.png", "corner_br.png", "flash.png", "ring.png", "smoke.png", "slot.png",
                 "slot_bulbs.png", "slot_bulbs_b.png", "lever.png", "coin.png", "fuse.png", "crate.png", "coins.png",
                 "coins_glint.png", "sign_glow.png"):
        ok &= check_edges(name, ())
    for name, sides in (("top.png", ("left", "right")), ("bulbs.png", ("left", "right")),
                        ("bulbs_b.png", ("left", "right")), ("base.png", ("left", "right")),
                        ("frame.png", ("top", "bottom")), ("frame_outer.png", ("top", "bottom")),
                        ("neon_side.png", ("top", "bottom")), ("neon_side_outer.png", ("top", "bottom")),
                        ("line.png", ("left", "right")), ("edge.png", ("left", "right", "top")), ("sign.png", ("right",)),
                        ("flame.png", ("left",))):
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
                 0.08 < lu < 0.2 and cov > 0.99 and all(abs(col[c] - BODY_MEAN[c]) < 0.01 for c in range(3)))
    for name in ("tab.png", "tab_selected.png", "button_plain.png", "button.png", "button_danger.png"):
        col, lu, cov = stats(name)
        ok &= report("plate %-17s mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f" % (
            name, col[0], col[1], col[2], lu, cov), lu < 0.42 and cov > 0.85)
    ok &= check_engine()
    return ok


MAKERS = [slot, slot_bulbs, slot_bulbs_b, lever, reel, reel_blur, coin, rocket, flame, body, frame, neon_side, top, bulbs,
          bulbs_b, base, corners, crest, glow, sign, sign_glow, coins, coins_glint, crate, fuse, mote, glint, ember, spark,
          flash, ring, smoke, tabs, buttons, line, edge]
PREVIEWS = [slot_big, rocket_big, coins_big]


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
