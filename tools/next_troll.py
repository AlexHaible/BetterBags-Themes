#!/usr/bin/env python3
# Makes the Races - Troll theme's art (a BetterBags Next theme): the Echo Isles at dusk. See themes/next/Troll.lua for
# the research and what is this theme's own. Lit from the top left, supersampled at the edges. Every random source is
# seeded: runs are byte-identical. Standard library only; the shared drawing helpers (PNG, height fields, checks) are
# tools/next_tauren.py's, copied. Run from the addon's root:
#   python3 tools/next_troll.py              (everything, then the checks)
#   python3 tools/next_troll.py frog mask    (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Troll")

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



# --- Materials ------------------------------------------------------------------------------------------------------
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55: lashed bamboo, carved tiki wood, palm thatch,
# jungle teal, bone, voodoo purple, mojo green, torch fire, blood red, leather cord.

BODY_MEAN = (0.095, 0.17, 0.15)
BAMBOO = [(0.0, (0.07, 0.05, 0.02)), (0.3, (0.27, 0.2, 0.08)), (0.55, (0.6, 0.5, 0.26)),
          (0.8, (0.82, 0.73, 0.42)), (1.0, (0.98, 0.93, 0.66))]
BAMBOOG = [(0.0, (0.03, 0.06, 0.02)), (0.3, (0.12, 0.24, 0.07)), (0.55, (0.34, 0.5, 0.15)),
           (0.8, (0.56, 0.7, 0.25)), (1.0, (0.8, 0.92, 0.45))]
TIKI = [(0.0, (0.03, 0.017, 0.01)), (0.3, (0.14, 0.08, 0.045)), (0.55, (0.34, 0.2, 0.11)),
        (0.8, (0.52, 0.33, 0.18)), (1.0, (0.76, 0.54, 0.32))]
TIKID = [(0.0, (0.02, 0.012, 0.008)), (0.3, (0.09, 0.055, 0.034)), (0.55, (0.2, 0.12, 0.07)),
         (0.8, (0.34, 0.22, 0.12)), (1.0, (0.55, 0.38, 0.22))]
THATCH = [(0.0, (0.08, 0.06, 0.02)), (0.3, (0.26, 0.2, 0.08)), (0.55, (0.5, 0.4, 0.19)),
          (0.8, (0.7, 0.58, 0.3)), (1.0, (0.9, 0.8, 0.5))]
BONE = [(0.0, (0.15, 0.13, 0.1)), (0.3, (0.46, 0.41, 0.31)), (0.55, (0.8, 0.74, 0.58)), (0.8, (0.93, 0.89, 0.74)),
        (1.0, (1.0, 0.98, 0.9))]
VOODOO = [(0.0, (0.06, 0.02, 0.1)), (0.3, (0.2, 0.09, 0.3)), (0.55, (0.46, 0.24, 0.6)),
          (0.8, (0.64, 0.4, 0.78)), (1.0, (0.86, 0.7, 0.96))]
MOJO = [(0.0, (0.02, 0.1, 0.04)), (0.3, (0.1, 0.34, 0.12)), (0.55, (0.3, 0.74, 0.28)),
        (0.8, (0.55, 0.94, 0.45)), (1.0, (0.85, 1.0, 0.75))]
CORD = [(0.0, (0.05, 0.035, 0.02)), (0.3, (0.18, 0.12, 0.065)), (0.55, (0.4, 0.28, 0.14)),
        (0.8, (0.6, 0.44, 0.24)), (1.0, (0.8, 0.64, 0.4))]
BLOOD = [(0.0, (0.1, 0.01, 0.01)), (0.3, (0.3, 0.04, 0.04)), (0.55, (0.55, 0.08, 0.07)),
         (0.8, (0.76, 0.2, 0.15)), (1.0, (0.95, 0.45, 0.36))]
TORCH = [(0.0, (0.3, 0.05, 0.0)), (0.3, (0.8, 0.25, 0.04)), (0.55, (1.0, 0.55, 0.1)),
         (0.8, (1.0, 0.8, 0.3)), (1.0, (1.0, 0.97, 0.8))]
JUNGLE = [(0.0, (0.02, 0.05, 0.04)), (0.3, (0.06, 0.12, 0.1)), (0.55, (0.095, 0.17, 0.15)),
          (0.8, (0.15, 0.25, 0.21)), (1.0, (0.24, 0.36, 0.3))]
SHADE = (0.01, 0.02, 0.015)
MOJO_C = (0.45, 0.95, 0.4)
VOODOO_C = (0.52, 0.28, 0.66)
BONE_C = (0.92, 0.88, 0.76)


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


# --- The frog (frog.png) --------------------------------------------------------------------------------------------
# 512 x 128: four square poses side by side facing LEFT (sit, crouch, leap stretched out, land squashed), a green tree
# frog with big gold eyes and a voodoo-purple mark on its belly and flank, lit from the top left. Each pose is ONE signed
# distance (a body and a head, eyes, four limbs and their toes, joined with a smooth minimum): one coverage, no inner
# outlines. The feet stand on y 120 in every pose so the engine can set them on the ground.

FROG_GREEN = (0.34, 0.72, 0.2)
FROG_DARK = (0.16, 0.45, 0.14)
FROG_BELLY = (0.88, 0.9, 0.5)
FROG_GOLD = (0.97, 0.76, 0.18)

POSES = {
    "sit": dict(body=(70, 92, 30, 25, 8), head=(45, 87, 22, 17, 0), eyes=[(40, 68, 9.0), (56, 66, 8.0)],
                caps=[(84, 96, 62, 114, 12, 6), (62, 114, 36, 119, 5, 3.4), (56, 98, 49, 113, 6.5, 4.2),
                      (49, 113, 31, 119, 4.4, 3.2), (66, 98, 61, 112, 5.5, 4)],
                toes=[(36, 119, 26, 114), (36, 119, 25, 119), (31, 119, 22, 122), (49, 113, 41, 112)]),
    "crouch": dict(body=(72, 99, 32, 20, 4), head=(43, 98, 21, 14, 8), eyes=[(37, 81, 8.6), (53, 79, 7.8)],
                   caps=[(88, 104, 66, 117, 13, 6), (66, 117, 40, 120, 5, 3.4), (52, 104, 36, 115, 6.2, 4.2),
                         (36, 115, 20, 120, 4.2, 3.2), (62, 106, 50, 116, 5.4, 4)],
                   toes=[(40, 120, 30, 115), (40, 120, 29, 120), (20, 120, 11, 117), (20, 120, 12, 122)]),
    "leap": dict(body=(70, 66, 30, 17, -26), head=(40, 53, 19, 14, -28), eyes=[(32, 36, 8.6), (47, 33, 7.8)],
                 caps=[(78, 74, 102, 92, 10, 6.5), (102, 92, 119, 107, 6.5, 3.6), (119, 107, 121, 119, 3.6, 2.6),
                       (50, 68, 26, 84, 5.4, 3.6), (26, 84, 12, 92, 3.6, 2.8), (58, 70, 40, 90, 5, 3.4),
                       (40, 90, 30, 100, 3.4, 2.6)],
                 toes=[(121, 119, 116, 123), (121, 119, 124, 123), (12, 92, 5, 90), (12, 92, 6, 95)]),
    "land": dict(body=(68, 101, 37, 16, 2), head=(37, 102, 22, 12, 4), eyes=[(32, 88, 8.4), (48, 86, 7.6)],
                 caps=[(92, 106, 113, 116, 11, 6.5), (113, 116, 90, 120, 5, 3.4), (50, 108, 28, 117, 6, 4),
                       (28, 117, 12, 121, 4.2, 3), (60, 108, 46, 118, 5, 4)],
                 toes=[(90, 120, 80, 117), (90, 120, 80, 122), (12, 121, 5, 118), (12, 121, 6, 124)]),
}


def frog_sampler(p, mode="full"):
    bx, by, brx, bry, bang = p["body"]
    hx, hy, hrx, hry, hang = p["head"]
    eyes = p["eyes"]
    caps = p["caps"]
    toes = p["toes"]

    def sample(x, y):
        db = sd_ell_rot(x, y, bx, by, brx, bry, bang)
        dh = sd_ell_rot(x, y, hx, hy, hrx, hry, hang)
        d = smin(db, dh, 8.0)
        for (ex, ey, er) in eyes:
            d = smin(d, math.hypot(x - ex, y - ey) - er, 3.0)
        for c in caps:
            d = smin(d, sd_cap(x, y, c), 5.0)
        for t in toes:
            d = smin(d, sd_segment(x, y, t[0], t[1], t[2], t[3]) - 1.9, 1.6)
        if mode == "eyes":
            d = 99.0
            for (ex, ey, er) in eyes:
                d = min(d, math.hypot(x - ex, y - ey) - er * 0.92)
        rim = max(0.0, -d)
        z = 3.2 * math.sqrt(rim) if rim < 9 else 9.6 + 0.2 * (rim - 9)
        lx, ly = local(x, y, bx, by, bang)
        col = mix(FROG_GREEN, FROG_DARK, clamp(0.5 - ly / (bry * 2.4)) * 0.9)
        belly = smoothstep(0.1, 0.55, ly / bry) * (1.0 - smoothstep(0.75, 1.2, abs(lx) / brx))
        hlx, hly = local(x, y, hx, hy, hang)
        throat = smoothstep(0.15, 0.7, hly / hry) * (1.0 - smoothstep(0.7, 1.1, abs(hlx) / hrx))
        inb = 1.0 - smoothstep(-1.0, 4.0, db)
        inh = 1.0 - smoothstep(-1.0, 4.0, dh)
        col = mix(col, FROG_BELLY, max(belly * inb, throat * 0.9 * inh))
        dm = abs(lx - 3) / (brx * 0.26) + abs(ly - bry * 0.34) / (bry * 0.5)
        col = mix(col, VOODOO_C, cover((dm - 1.0) * 5.0, 1.0) * 0.95)
        col = mix(col, MOJO_C, cover(math.hypot(lx - 3, ly - bry * 0.34) - 2.0, 0.8))
        for k in (-1, 1):
            sl = abs((lx - k * brx * 0.38) * 0.7 + (ly + bry * 0.58) * 1.0)
            col = mix(col, VOODOO_C, 0.8 * cover(sl - 1.8, 0.9) * cover(abs(ly + bry * 0.58) - 3.0, 1.0)
                      * cover(abs(lx - k * brx * 0.38) - 7.0, 1.0))
        c0 = caps[0]
        th = sd_segment(x, y, c0[0], c0[1], c0[2], c0[3])
        band = math.sin(((x - c0[0]) * (c0[2] - c0[0]) + (y - c0[1]) * (c0[3] - c0[1])) /
                        max(1.0, math.hypot(c0[2] - c0[0], c0[3] - c0[1])) * 0.62)
        if th < c0[4] * 0.8 and band > 0.8 and db > 3.0:
            col = mix(col, VOODOO_C, 0.6)
        for (ex, ey, er) in eyes:
            de = math.hypot(x - ex, y - ey) - er
            if de < 0:
                if mode == "closed":
                    col = mix(FROG_GREEN, (0.06, 0.2, 0.08), cover(abs((y - ey) - 0.15 * er) - 0.6, 0.7) *
                              cover(abs(x - ex) - er * 0.62, 1.0))
                else:
                    ec = FROG_GOLD
                    ec = mix(ec, (0.7, 0.4, 0.08), smoothstep(0.1, 0.9, (y - ey) / er) * 0.5)
                    ec = mix(ec, (0.03, 0.03, 0.04), cover(math.hypot((x - ex + er * 0.28) / (er * 0.3),
                                                                      (y - ey) / (er * 0.62)) - 1.0,
                                                           0.25 / max(er * 0.3, 1.0)))
                    ec = mix(ec, (1, 1, 0.92), cover(math.hypot(x - ex + er * 0.12, y - ey + er * 0.34) - er * 0.16,
                                                     0.6))
                    lid = smoothstep(ey - er * 0.45, ey - er * 0.1, y)
                    col = mix(FROG_GREEN, ec, lid) if mode != "eyes" else ec
        sm = abs(math.hypot((x - (hx - hrx * 0.1)) / (hrx * 0.86), (y - (hy + hry * 0.2)) / (hry * 0.5)) - 1.0)
        if hly > 0 and hlx < 0 and sm < 0.06:
            col = mix(col, (0.08, 0.22, 0.08), 0.8)
        return d, z, col, 0.9

    return sample


def frog_pose(img, k, name, mode="full"):
    shade_surface(img, k * 128, 0, 128, 128, frog_sampler(POSES[name], mode), depth=1.05, gain=1.05, spec=0.5, gloss=22)


def frog():
    img = Image(512, 128)
    for k, name in enumerate(("sit", "crouch", "leap", "land")):
        frog_pose(img, k, name)
    return img.save("frog.png")


def dark_sheet(path, src, scale=3):
    """A preview: the file over a dark ground, each pixel scale times as large (for looking at)."""
    w, h, px = read_rgba(src)
    out = Image(w * scale, h * scale, (0.07, 0.1, 0.1, 1.0))
    for y in range(h * scale):
        for x in range(w * scale):
            p = px[(y // scale) * w + x // scale]
            out.over(y * out.w + x, (p[0] / 255, p[1] / 255, p[2] / 255), p[3] / 255)
    write_png(path, out.w, out.h, (out.r, out.g, out.b, out.a))



# --- The tiki mask (mask.png, jaw.png, mask_eyes.png) ----------------------------------------------------------------
# Three files on one 256 canvas: mask.png the carved face (a shield of dark wood: heavy painted brow, hollow eye sockets,
# a nose, cheeks, two bone tusks curling up from the mouth, a crest of three spikes and two ear plates; a bone band, a
# voodoo-purple band and a mojo-green line across the brow, a diamond between) whose MOUTH is an open dark gap with a
# row of upper teeth and no jaw; jaw.png (256 x 128) the lower jaw alone, its top edge (the lip with lower teeth) on its
# row 12, which sits on the mask's row JAW_SHUT_Y + 12 = MOUTH_Y when the mouth is shut; mask_eyes.png the eyes' glow
# alone, white and soft, which lies on the mask exactly. The face is one signed distance (one coverage, no inner
# outlines); its carving is height only.

MOUTH_Y = 150.0
JAW_SHUT_Y = 138.0
SOCKETS = [(88.0, 104.0, 19.0, 14.5, -14.0), (168.0, 104.0, 19.0, 14.5, 14.0)]
WOODM = (0.36, 0.21, 0.12)


def tusk_pts(side):
    pts = bezier((128 + side * 34, 166), (128 + side * 74, 204), (128 + side * 104, 168), (128 + side * 84, 112), 20)
    return pts


def poly_tube(x, y, pts, r0, r1):
    """(distance to the surface of a tapering tube along pts, how far along 0..1)."""
    n = len(pts) - 1
    best, bt = 1e9, 0.0
    for i in range(n):
        ax, ay = pts[i]
        bx, by = pts[i + 1]
        dx, dy = bx - ax, by - ay
        ll = dx * dx + dy * dy
        t = clamp(((x - ax) * dx + (y - ay) * dy) / ll) if ll > 1e-9 else 0.0
        e = math.hypot(x - ax - dx * t, y - ay - dy * t) - lerp(r0, r1, (i + t) / n)
        if e < best:
            best, bt = e, (i + t) / n
    return best, bt


MASK_NOISE = None


def face_dist(x, y):
    a = sd_ell_rot(x, y, 128, 92, 78, 84)
    b = sd_ell_rot(x, y, 128, 138, 58, 58)
    return smin(a, b, 16.0)


def mask_sampler():
    gn = Noise(71001, 64, 64)
    tusks = [tusk_pts(-1), tusk_pts(1)]
    spikes = [[(128, 4), (146, 40), (110, 40)], [(86, 18), (106, 46), (70, 46)], [(170, 18), (186, 46), (150, 46)]]
    ears = [(34.0, 98.0, 17.0), (222.0, 98.0, 17.0)]

    def sample(x, y):
        df = face_dist(x, y)
        d = df
        for sp in spikes:
            d = smin(d, sd_poly(x, y, sp) - 1.5, 7.0)
        for (ex, ey, er) in ears:
            d = smin(d, math.hypot(x - ex, y - ey) - er, 3.0)
            d = smin(d, sd_segment(x, y, ex, ey, 128 + (50 if ex > 128 else -50), ey) - 6.0, 4.0)
        dt, tt = 99.0, 0.0
        for side, pts in zip((-1, 1), tusks):
            e, t = poly_tube(x, y, pts, 10.0, 2.0)
            if e < dt:
                dt, tt = e, t
        d = smin(d, dt, 5.0)
        # the mouth's gap: a dark half-ellipse under the lip line, cut out of the face's wood
        dm = max(sd_ell_rot(x, y, 128, MOUTH_Y, 42, 34), MOUTH_Y - y)
        # carving: a dome of the face, a brow, a nose, cheeks, sockets sunk, the gap sunk
        rim = max(0.0, -df)
        z = 19.0 * math.sqrt(1 - (1 - clamp(rim / 34.0)) ** 2)
        for side in (-1, 1):
            e = sd_segment(x, y, 128 + side * 78, 74, 128 + side * 12, 92) - 9.0
            if e < 0:
                z += 7.0 * math.sqrt(max(0.0, 1 - (1 - clamp(-e / 9.0)) ** 2))
            cb = math.hypot((x - 128 - side * 46) / 20.0, (y - 138) / 15.0)
            if cb < 1:
                z += 5.0 * math.sqrt(1 - cb * cb)
        nose = sd_segment(x, y, 128, 100, 128, 138) - lerp(5.0, 9.5, clamp((y - 100) / 38.0))
        if nose < 0:
            z += 5.0 * math.sqrt(max(0.0, 1 - (1 - clamp(-nose / 6.0)) ** 2))
        for sx, sy, srx, sry, sa in SOCKETS:
            ds = sd_ell_rot(x, y, sx, sy, srx, sry, sa)
            if ds < 4:
                z -= 12.0 * (1 - smoothstep(-5.0, 4.0, ds))
        if dm < 5:
            z -= 18.0 * (1 - smoothstep(-6.0, 5.0, dm))
        if dt < 0:
            z = max(z, 10.0 + 5.0 * math.sqrt(max(0.0, 1 - (1 - clamp(-dt / 6.0)) ** 2)))
        grain = gn.fbm(x / 3.0, y / 18.0, 3)
        z += 0.6 * grain
        # colour
        col = mix(WOODM, (0.46, 0.27, 0.15), clamp(0.5 + 0.6 * grain))
        col = mix(col, (0.2, 0.11, 0.06), clamp(0.25 + 0.7 * grain) * 0.35)
        # forehead bands
        band_in = 1.0 - smoothstep(60.0, 68.0, abs(x - 128))
        if 26 < y < 68:
            zig = abs(((x - 128) % 14.0) - 7.0) / 7.0
            bone_edge = 29.0 + 8.0 * (1 - zig)
            col = mix(col, BONE_C, cover(bone_edge - y, 0.9) * cover(y - 27.0, 0.9) * band_in)
            col = mix(col, VOODOO_C, cover(abs(y - 46.0) - 4.2, 0.9) * band_in)
            col = mix(col, MOJO_C, cover(abs(y - 53.0) - 1.1, 0.8) * band_in)
        dd = abs(x - 128) / 11.0 + abs(y - 40.0) / 13.0
        col = mix(col, BONE_C, cover((dd - 1.0) * 8.0, 1.0))
        col = mix(col, VOODOO_C, cover((dd - 0.62) * 8.0, 1.0))
        col = mix(col, MOJO_C, cover(math.hypot(x - 128, y - 40.0) - 2.6, 0.8))
        # brow bone, purple underline
        for side in (-1, 1):
            e = sd_segment(x, y, 128 + side * 78, 74, 128 + side * 12, 92) - 9.0
            if e < 0:
                col = mix(col, (0.78, 0.7, 0.52), 0.8 * cover(e + 6.0, 1.0))
                col = mix(col, VOODOO_C, 0.9 * cover(abs(e + 1.2) - 0.9, 0.7))
        # cheek slashes
        for side in (-1, 1):
            for k in range(3):
                sx = 128 + side * (58 + k * 11)
                sl = abs((x - sx) * 0.55 * side + (y - 140.0))
                col = mix(col, VOODOO_C if k != 1 else MOJO_C,
                          0.9 * cover(sl - 2.0, 0.9) * cover(abs(y - 140.0) - 11.0, 1.0)
                          * cover(abs(x - sx) - 6.0, 1.0))
        # chin ring under the mouth gap
        # ear plates: purple ring, bone middle
        for (ex, ey, er) in ears:
            de = math.hypot(x - ex, y - ey)
            col = mix(col, VOODOO_C, cover(abs(de - er * 0.62) - 3.0, 0.9) * cover(de - er, 1.0))
            col = mix(col, BONE_C, cover(de - er * 0.3, 0.8))
        # crest painted purple with bone tips
        if y < 44:
            for sp in spikes:
                es = sd_poly(x, y, sp)
                if es < 0:
                    col = mix(col, VOODOO_C, 0.9 * (1 - smoothstep(4, 22, y - sp[0][1] + 0)))
                    col = mix(col, BONE_C, 0.9 * (1 - smoothstep(0, 10, y - sp[0][1])))
        # the sockets, the gap
        for sx, sy, srx, sry, sa in SOCKETS:
            ds = sd_ell_rot(x, y, sx, sy, srx, sry, sa)
            col = mix(col, (0.015, 0.03, 0.025), cover(ds + 0.5, 0.9))
            col = mix(col, (0.04, 0.16, 0.07), cover(sd_ell_rot(x, y, sx, sy, srx * 0.5, sry * 0.45, sa) + 1.0, 8.0) *
                      cover(ds + 1.5, 1.0) * 0.5)
        col = mix(col, (0.025, 0.012, 0.035), cover(dm + 0.5, 0.9))
        col = mix(col, (0.12, 0.05, 0.16), cover(dm + 0.5, 0.9) * (1 - smoothstep(0.0, 22.0, y - MOUTH_Y)) * 0.0)
        # upper teeth, hanging from the lip line
        for k in range(5):
            tx = 128 + (k - 2) * 15.0
            e = sd_box(x, y, tx, MOUTH_Y + 4.0, 5.4, 8.0, 2.6)
            if e < 1.0:
                col = mix(col, BONE_C, cover(e, 0.9))
                z = max(z, 4.0 + 3.0 * (1 - clamp(abs(x - tx) / 5.2)))
                d = d
        # tusks bone, banded
        if dt < 1.0:
            tc = mix(BONE_C, (0.7, 0.62, 0.45), smoothstep(0.55, 1.0, tt) * 0.3)
            ring = cover(abs(((tt * 9.0) % 1.0) - 0.5) - 0.06, 0.1)
            tc = mix(tc, VOODOO_C, 0.0)
            col = mix(col, tc, cover(dt, 0.9))
            if 0.12 < tt < 0.78 and abs(((tt * 7.0) % 1.0) - 0.5) < 0.07:
                col = mix(col, VOODOO_C, 0.85 * cover(dt + 1.0, 0.8))
        return d, z, col, 0.5

    return sample


def mask():
    img = Image(256, 256)
    shade_surface(img, 0, 0, 256, 256, mask_sampler(), depth=0.9, gain=1.0, spec=0.3, gloss=18)
    return img.save("mask.png")


def jaw_sampler():
    gn = Noise(71002, 64, 64)

    def sample(x, y):
        # a chin: wide at the lip (jaw row 12), round below; a flat top
        a = sd_ell_rot(x, y, 128, 26, 60, 72)
        d = -smin(-a, y - 8.0, 10.0)
        d = smin(d, sd_box(x, y, 128, 22, 50, 14, 8.0), 8.0)
        # lower teeth over the lip
        for k in range(4):
            tx = 128 + (k - 1.5) * 15.0
            d = min(d, sd_box(x, y, tx, 10.0, 4.4, 6.0, 2.0))
        rim = max(0.0, -d)
        z = 15.0 * math.sqrt(1 - (1 - clamp(rim / 30.0)) ** 2)
        grain = gn.fbm(x / 3.0, y / 18.0, 3)
        z += 0.6 * grain
        col = mix(WOODM, (0.46, 0.27, 0.15), clamp(0.5 + 0.6 * grain))
        # the mouth's inside shows along the top: dark above the lip band
        col = mix(col, VOODOO_C, cover(abs(y - 44.0) - 4.0, 0.9))
        col = mix(col, BONE_C, cover(abs(y - 33.0) - 1.2, 0.8) * 0.9)
        zig = abs(((x - 128) % 14.0) - 7.0) / 7.0
        col = mix(col, MOJO_C, cover(abs(y - (58.0 + 6.0 * zig)) - 1.1, 0.8) * 0.9 * (1 - smoothstep(48, 62, abs(x - 128))))
        dd = abs(x - 128) / 10.0 + abs(y - 76.0) / 11.0
        col = mix(col, BONE_C, cover((dd - 1.0) * 8.0, 1.0))
        col = mix(col, VOODOO_C, cover((dd - 0.6) * 8.0, 1.0))
        col = mix(col, MOJO_C, cover(math.hypot(x - 128, y - 76.0) - 2.4, 0.8))
        for k in range(4):
            tx = 128 + (k - 1.5) * 15.0
            e = sd_box(x, y, tx, 10.0, 4.4, 6.0, 2.0)
            if e < 1.0:
                col = mix(col, BONE_C, cover(e, 0.9))
                z = max(z, 3.0 + 3.0 * (1 - clamp(abs(x - tx) / 4.4)))
        return d, z, col, 0.5

    return sample


def jaw():
    img = Image(256, 128)
    shade_surface(img, 0, 0, 256, 128, jaw_sampler(), depth=0.9, gain=1.0, spec=0.3, gloss=18)
    return img.save("jaw.png")


def mask_eyes():
    img = white(256, 256)
    for sx, sy, srx, sry, sa in SOCKETS:
        for y in range(max(0, int(sy - 40)), min(256, int(sy + 40))):
            for x in range(max(0, int(sx - 44)), min(256, int(sx + 44))):
                ds = sd_ell_rot(x + 0.5, y + 0.5, sx, sy, srx, sry, sa)
                core = sd_ell_rot(x + 0.5, y + 0.5, sx, sy, srx * 0.55, sry * 0.5, sa)
                a = cover(core, 3.0) * 1.0
                a = max(a, 0.55 * (1 - smoothstep(-3.0, 2.0, ds)))
                a = max(a, 0.3 * math.exp(-(max(ds, 0.0) / 7.0) ** 2))
                i = y * 256 + x
                img.a[i] = max(img.a[i], clamp(a))
    return img.save("mask_eyes.png")


def mask_preview(path):
    """The mask with its jaw shut, half open and wide open, eyes lit, over a dark ground, each at x2."""
    face = None
    out = Image(256 * 3 * 2, 256 * 2, (0.07, 0.1, 0.1, 1.0))
    fw, fh, fp = read_rgba("mask.png")
    jw_, jh, jp = read_rgba("jaw.png")
    ew, eh, ep = read_rgba("mask_eyes.png")
    for n, drop in enumerate((0.0, 12.0, 30.0)):
        for y in range(256 * 2):
            for x in range(256 * 2):
                X, Y = x // 2, y // 2
                o = n * 512 + x
                # jaw behind? the jaw is drawn over the face
                p = fp[Y * 256 + X]
                out.over(y * out.w + o, (p[0] / 255, p[1] / 255, p[2] / 255), p[3] / 255)
                jy = Y - int(JAW_SHUT_Y + drop)
                if 0 <= jy < 128:
                    q = jp[jy * 256 + X]
                    out.over(y * out.w + o, (q[0] / 255, q[1] / 255, q[2] / 255), q[3] / 255)
                e = ep[Y * 256 + X][3] / 255
                if e > 0:
                    i = y * out.w + o
                    out.r[i] = min(1, out.r[i] + MOJO_C[0] * e)
                    out.g[i] = min(1, out.g[i] + MOJO_C[1] * e)
                    out.b[i] = min(1, out.b[i] + MOJO_C[2] * e)
    write_png(path, out.w, out.h, (out.r, out.g, out.b, out.a))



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


def mask_full(drop=0.0):
    """The face with its jaw shut (drop 0), over a 256 canvas, eyes painted lit: for the emblem and the totem."""
    img = load("mask.png")
    jw = load("jaw.png")
    paste(img, jw, 0, int(JAW_SHUT_Y + drop))
    eyes = load("mask_eyes.png")
    for i in range(img.w * img.h):
        if eyes.a[i] > 0 and img.a[i] > 0:
            img.lighten(i, MOJO_C, eyes.a[i] * 0.9)
            img.lighten(i, (0.85, 1.0, 0.8), max(0.0, eyes.a[i] - 0.6) * 1.5)
    return img


# --- Body -----------------------------------------------------------------------------------------------------------
# The body, 256 x 256, opaque, tiled both ways: a plaited palm-leaf mat in deep jungle teal (strips 16 wide, over and under),
# the strips' fibres running along them, a few very faint painted marks (a purple diamond with a green dot) far apart, so
# items read over it. Rescaled to BODY_MEAN.

def body():
    s = 256
    fib = Noise(72001, 32, 256)
    fibv = Noise(72005, 256, 32)
    broad = Noise(72002, 4, 4)
    patch = Noise(72003, 8, 8)
    rng = random.Random(72004)
    tone_strip = [[rng.uniform(-0.04, 0.04) for _ in range(32)] for _ in range(2)]
    H = [0.0] * (s * s)
    T = [0.0] * (s * s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            ci, cj = int(X // 8), int(Y // 8)
            u, v = (X % 8) / 8.0, (Y % 8) / 8.0
            horiz_over = (ci + cj) % 4 < 2
            ph = math.sin(math.pi * v) ** 0.6
            pv = math.sin(math.pi * u) ** 0.6
            if horiz_over:
                z = 0.8 * ph
                z += 0.22 * fib.at(X / 8.0, Y)
                tn = tone_strip[0][cj % 32]
                gap = 1.0 - smoothstep(0.0, 0.18, v) * (1 - smoothstep(0.82, 1.0, v)) * 0
            else:
                z = 0.8 * pv
                z += 0.22 * fibv.at(X, Y / 8.0)
                tn = tone_strip[1][ci % 32]
            under = 0.0 if horiz_over else 0.0
            if horiz_over:
                z -= 0.0
            else:
                z -= 0.0
            # the strip underneath dips: its middle lower
            if horiz_over:
                z += 0.35 * (1 - pv) * 0.0
            H[y * s + x] = z
            edge_dark = 0.0
            if horiz_over:
                edge_dark = 0.09 * (1 - smoothstep(0.0, 0.2, min(v, 1 - v)))
            else:
                edge_dark = 0.09 * (1 - smoothstep(0.0, 0.2, min(u, 1 - u)))
            T[y * s + x] = (0.1 * patch.fbm(X / 32, Y / 32, 2) + 0.05 * broad.fbm(X / 64, Y / 64, 2) + tn * 0.7
                            - edge_dark + (0.03 if horiz_over else -0.01))
    base = []
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            gx = (H[y * s + (x + 1) % s] - H[y * s + (x - 1) % s]) * 0.5
            gy = (H[((y + 1) % s) * s + x] - H[((y - 1) % s) * s + x]) * 0.5
            n = norm3(-gx * 0.9, -gy * 0.9, 1.0)
            t = 0.55 + (dot_l(n) - LIGHT[2]) * 0.55 + T[y * s + x]
            col = ramp(JUNGLE, t)
            for (mx, my) in ((72.0, 80.0), (200.0, 208.0)):
                dm = abs(X - mx) / 9.0 + abs(Y - my) / 12.0
                col = mix(col, (0.3, 0.16, 0.4), 0.2 * cover((dm - 1.0) * 6.0, 1.0) * (1 - cover((dm - 0.62) * 6.0, 1.0)))
                col = mix(col, (0.2, 0.5, 0.2), 0.2 * cover(math.hypot(X - mx, Y - my) - 1.8, 0.8))
            base.append(col)
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / (s * s))
        chans[c][:] = [b[c] * k for b in base]
    return img.save("body.png")


# --- Bamboo ---------------------------------------------------------------------------------------------------------

def bamboo_tone(seed, w, h, sx, sy):
    """Culm grain on a ramp with a faint green-yellow drift, long fibres."""
    n = Noise(seed, max(1, int(w // sx)), max(1, int(h // sy)))
    m = Noise(seed + 1, max(1, int(w // (sx * 5))), max(1, int(h // (sy * 3))))

    def tone(x, y):
        return 0.09 * n.fbm(x / sx, y / sy, 3) + 0.08 * m.fbm(x / (sx * 5), y / (sy * 3), 2) - 0.1

    def bump(x, y):
        return 0.4 * n.fbm(x / sx + 5, y / sy + 3, 3)

    return tone, bump


def pole_vertical(c, cx, hw, seed, node_every=64.0, off=0.0, lash=True):
    """A bamboo culm down the file (centre cx, half width hw, tiled down every 256): lengthwise grain, a highlight down its
    left, a node every node_every (a raised collar with a dark band each side), a cord lashing at every other node."""
    top = hw * 0.62
    tone, bump = bamboo_tone(seed, c.w, c.h, 2.2, 22.0)
    f = Forge()
    f.shape(lambda x, y: sd_box(x, y, cx, 128.0, hw, 400.0, 0.0), (cx - hw, -80, cx + hw, 336), bevel=hw, top=top,
            bump=lambda x, y: bump(x, y) * 1.6)
    nodes = [off + k * node_every for k in range(int(256 / node_every) + 2)]
    for ny in nodes:
        f.shape(lambda x, y, ny=ny: sd_box(x, y, cx, ny, hw + 2.0, 3.0, 1.4), (cx - hw - 3, ny - 4, cx + hw + 3, ny + 4),
                bevel=2.2, top=top * 0.5 + 1.6, z=top * 0.55)
    f.tile(None, 256)
    c.draw(f, BAMBOO, tone=lambda x, y: tone(x, y) * 1.4 + 0.03, shade=0.55, offset=(1.2, 1.6), blur=1.0, spec=0.3,
           gloss=20, gain=1.2)
    for ny in nodes:
        for yy in (ny - 4.6, ny + 4.6):
            c.tint(lambda x, y, yy=yy: cover(abs(((y - yy + 128.0) % 256.0) - 128.0) - 1.0, 0.8) *
                   (1 - smoothstep(hw + 1.0, hw + 3.0, abs(x - cx))),
                   (0.16, 0.1, 0.03), 0.6, ref=0.4)
    c.tint(lambda x, y: math.exp(-((x - (cx - hw * 0.45)) / (hw * 0.22)) ** 2) * (1 - smoothstep(hw - 1.5, hw, abs(x - cx))),
           (1.0, 0.95, 0.72), 0.28, ref=0.5, floor=0.6)
    if lash:
        L = Forge()
        for k, ny in enumerate(nodes):
            if k % 2 == 0:
                thong_wrap(L, cx, hw + 0.8, ny + 5.5, ny + 17.0, top * 0.9, 5, slant=2.0, w=1.1)
        L.tile(None, 256)
        c.draw(L, CORD, shade=0.5, offset=(0.8, 1.1), blur=0.7, spec=0.35, gloss=18)
    return f


def pole_horizontal(c, cy, hh, seed, node_every=64.0, off=0.0, w=256):
    top = hh * 0.62
    tone, bump = bamboo_tone(seed, c.w, c.h, 20.0, 3.0)
    f = Forge()
    f.shape(lambda x, y: sd_box(x, y, 128.0, cy, 400.0, hh, 0.0), (-80, cy - hh, 336, cy + hh), bevel=hh, top=top,
            bump=bump)
    k = 0
    while off + k * node_every < 256 + node_every:
        nx = off + k * node_every
        f.shape(lambda x, y, nx=nx: sd_box(x, y, nx, cy, 2.6, hh + 1.4, 1.2), (nx - 3, cy - hh - 2, nx + 3, cy + hh + 2),
                bevel=2.0, top=top * 0.5 + 1.2, z=top * 0.55)
        k += 1
    f.tile(256)
    c.draw(f, BAMBOO, tone=tone, shade=0.55, offset=(1.2, 1.8), blur=1.1, spec=0.3, gloss=20, gain=1.15)
    L = Forge()
    k = 0
    while off + k * node_every < 256 + node_every:
        nx = off + k * node_every
        thong_wrap_h(L, cy, hh + 0.4, nx + 5.0, nx + 15.0, top * 0.9, 4, slant=2.0, w=1.0)
        k += 1
    L.tile(256)
    c.draw(L, CORD, shade=0.5, offset=(0.8, 1.1), blur=0.7, spec=0.35, gloss=18)
    return f


def rect_in(x, y, x0, y0, x1, y1, r=0.4):
    return cover(sd_box(x, y, (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2, (y1 - y0) / 2, r), 0.8)


# --- The frame ------------------------------------------------------------------------------------------------------
# frame.png 64 x 256, tiled down every 256 (the bag's inner side: it straddles the edge, the file's middle): a bamboo pole
# (centre 30, 28 across) with a node every 64 lashed with cord, and beside it, on the body's side, a thin carved tiki
# strip (x 44 to 54): dark wood carved with a stack of little diamonds painted purple and bone, a mojo dot each.
# frame_outer.png the outer side's own drawing (shapes mirrored, the light not).

def frame_art(right):
    w, h = 64, 256
    c = Ctx(w, h, right)
    pole_vertical(c, 30.0, 14.0, 72101, 64.0, 0.0)
    tone, bump = wood_tone(72102, w, h, 3.0, 16.0)
    st = Forge()
    st.shape(lambda x, y: sd_box(x, y, 49.0, 128.0, 4.5, 400.0, 0.0), (44, -80, 54, 336), bevel=3.0, top=2.2, bump=bump)
    st.tile(None, 256)
    c.draw(st, TIKID, tone=tone, shade=0.5, offset=(1.0, 1.4), blur=0.9, spec=0.25, gloss=16, gain=1.1)
    for k in range(-1, 9):
        cy = 16.0 + 32.0 * k
        dd = lambda x, y, cy=cy: abs(x - 49.0) / 3.4 + abs(y - cy) / 7.5
        c.tint(lambda x, y, dd=dd: cover((dd(x, y) - 1.0) * 4.5, 1.0), BONE_C, 0.9, box=(44, cy - 9, 54, cy + 9), ref=0.3)
        c.tint(lambda x, y, dd=dd: cover((dd(x, y) - 0.6) * 4.5, 1.0), VOODOO_C, 0.95, box=(44, cy - 9, 54, cy + 9), ref=0.3)
        c.tint(lambda x, y, cy=cy: cover(math.hypot(x - 49.0, y - cy) - 0.9, 0.7), MOJO_C, 0.95, box=(46, cy - 3, 52, cy + 3),
               ref=0.3)
    return c.img


def frame():
    frame_art(False).save("frame.png")
    return frame_art(True).save("frame_outer.png")


# --- Top and base ---------------------------------------------------------------------------------------------------
# top.png 256 x 64, tiled across: a bamboo rail along the bag's top (y 35 to 57, a node every 64 lashed with cord) with
# palm thatch lying ON TOP of it (rows of long leaflets rising from the rail, their tips up to y 8, none hanging below),
# and under the thatch's bound edge a row of little bone tusks and purple dots painted on the rail. Clear above and below.

def leaflet(x0, y0, x1, y1, wd):
    pts = feather_like(x0, y0, x1, y1, wd)
    return pts


def feather_like(x0, y0, x1, y1, w, n=10):
    dx, dy = x1 - x0, y1 - y0
    ln = math.hypot(dx, dy)
    ux, uy = dx / ln, dy / ln
    px, py = -uy, ux
    up, dn = [], []
    for i in range(n + 1):
        t = i / n
        wd = w * math.sin(math.pi * min(1.0, t * 1.0 + 0.0)) ** 0.7 * (1 - 0.15 * t)
        up.append((x0 + dx * t + px * wd, y0 + dy * t + py * wd))
        dn.append((x0 + dx * t - px * wd, y0 + dy * t - py * wd))
    return up + dn[::-1]


def blade(bx, by, dx, ln, wd):
    """A palm blade lying from (bx, by) up and across by (dx, -ln): a lens."""
    return feather_like(bx, by, bx + dx, by - ln, wd, 12)


# step, shortest, longest, widest lean, half width, tone, stagger: back row long and dark, front row short and bright
THATCH_ROWS = [(12.0, 16.0, 22.0, 30.0, 4.6, -0.14, 0.0), (12.0, 13.0, 18.0, 26.0, 4.4, 0.0, 1.0),
               (10.0, 9.0, 13.0, 20.0, 3.8, 0.12, 2.0)]


def top():
    w, h = 256, 64
    c = Ctx(w, h)
    cy, hh = 47.0, 10.0
    rng = random.Random(72201)
    tn = Noise(72202, 64, 16)
    for (step, ln0, ln1, dxm, wd, toff, z0) in THATCH_ROWS:
        blades = []
        for k in range(int(256 / step)):
            bx = (k + rng.uniform(-0.2, 0.2)) * step + (4.0 if z0 == 1.0 else 0.0)
            blades.append((bx, 43.0 + rng.uniform(-1, 1), rng.uniform(dxm * 0.7, dxm), rng.uniform(ln0, ln1)))
        th = Forge()
        for (bx, by, dx, ln) in blades:
            sd, box = poly(blade(bx, by, dx, ln, wd))
            th.shape(sd, box, bevel=1.4, top=1.1, z=z0 * 0.4, ridge=0.15)
        th.tile(256)
        tone = lambda x, y, toff=toff: toff + 0.1 * tn.fbm(x / 4.0, y / 8.0, 2)
        c.draw(th, THATCH, tone=tone, shade=0.5, offset=(1.0, 1.4), blur=0.8, spec=0.15, gloss=12, gain=1.15)
        for (bx, by, dx, ln) in blades:
            for sh in (-256.0, 0.0, 256.0):
                x0 = bx + sh
                if x0 < -30 or x0 > 290:
                    continue
                c.tint(lambda x, y, x0=x0, by=by, dx=dx, ln=ln: cover(sd_segment(x, y, x0, by, x0 + dx, by - ln) - 0.45, 0.6),
                       (0.95, 0.85, 0.5), 0.35, box=(x0 - 2, by - ln - 2, x0 + dx + 2, by + 2), ref=0.4)
    pole_horizontal(c, cy, hh, 72203)
    bd = Forge()
    bd.bar([(-4.0, 39.0), (260.0, 39.0)], 1.3, 1.3, 3.2)
    bd.tile(256)
    c.draw(bd, CORD, shade=0.5, offset=(0.7, 1.0), blur=0.6, spec=0.35, gloss=18)
    for k in range(-1, 9):
        x0 = 32.0 * k + 16.0
        if int(k) % 2 == 0:
            tus = poly([(x0 - 3.4, cy - 4.0), (x0 + 3.4, cy - 4.0), (x0, cy + 6.0)])[0]
            c.tint(lambda x, y, tus=tus: cover(tus(x, y), 0.8), BONE_C, 0.95, box=(x0 - 5, cy - 6, x0 + 5, cy + 8), ref=0.3)
        else:
            c.tint(lambda x, y, x0=x0: cover(math.hypot(x - x0, y - cy) - 2.4, 0.8), VOODOO_C, 0.95,
                   box=(x0 - 4, cy - 4, x0 + 4, cy + 4), ref=0.3)
            c.tint(lambda x, y, x0=x0: cover(math.hypot(x - x0, y - cy) - 0.8, 0.7), MOJO_C, 0.95,
                   box=(x0 - 2, cy - 2, x0 + 2, cy + 2), ref=0.3)
    return c.img.save("top.png")


def base():
    w, h = 256, 32
    c = Ctx(w, h)
    cy, hh = 16.0, 8.0
    pole_horizontal(c, cy, hh, 72301)
    for k in range(-1, 9):
        x0 = 32.0 * k + 16.0
        col = VOODOO_C if int(k) % 2 == 0 else BONE_C
        c.tint(lambda x, y, x0=x0: cover(sd_box(x, y, x0, cy, 7.0, 1.3, 0.0), 0.8), col, 0.9,
               box=(x0 - 9, cy - 3, x0 + 9, cy + 3), ref=0.3)
    return c.img.save("base.png")


# --- Corners --------------------------------------------------------------------------------------------------------
# corner_tl/tr/bl/br.png 64 x 64: a solid lashed joint (the file's 10 to 54 square fully opaque): a block of dark wood
# under two crossed bamboo poles bound with cord, a small carved tiki face (brow, two sunk eyes with a mojo spark, a bone
# mouth bar) set on the binding. Drawn once, lit from the top left, mirrored for each corner (shapes, not light), each with
# its own grain.

CORNER_LO, CORNER_HI = 10.0, 54.0


def corners():
    s, cc, hw = 64, 32.0, (CORNER_HI - CORNER_LO) / 2
    for name, sx, sy in (("corner_tl.png", -1, -1), ("corner_tr.png", 1, -1), ("corner_bl.png", -1, 1),
                         ("corner_br.png", 1, 1)):
        seed = 72401 + sx + 3 * sy
        flipx, flipy = sx > 0, sy > 0

        def mp(x, y, flipx=flipx, flipy=flipy):
            return (s - x if flipx else x), (s - y if flipy else y)

        def ins(fn, flipx=flipx, flipy=flipy):
            return lambda x, y: fn(s - x if flipx else x, s - y if flipy else y)

        img = Image(s, s)
        tone, bump = wood_tone(seed, s, s, 4.0, 4.0)
        blk = Forge()
        blk.shape(lambda x, y: sd_box(x, y, cc, cc, hw, hw, 3.0), (CORNER_LO, CORNER_LO, CORNER_HI, CORNER_HI),
                  bevel=2.4, top=1.4, bump=bump)
        blk.build(s, s)
        blk.draw(img, TIKID, shade=0.6, offset=(1.2, 1.7), blur=1.0, spec=0.2, gloss=16, gain=1.1, tone=tone, mapping=mp)
        pl = Forge()
        pl.shape(lambda x, y: sd_box(x, y, 31.0, 22.0, 26.0, 5.6, 1.2), (5, 16, 57, 28), bevel=5.0, top=3.4, bump=bump)
        pl.shape(lambda x, y: sd_box(x, y, 22.0, 31.0, 5.6, 26.0, 1.2), (16, 5, 28, 57), bevel=5.0, top=3.4, z=0.5,
                 bump=bump)
        for nx in (13.0, 46.0):
            pl.shape(lambda x, y, nx=nx: sd_box(x, y, nx, 22.0, 2.0, 6.8, 1.0), (nx - 3, 14, nx + 3, 30), bevel=1.6,
                     top=2.4, z=2.2)
            pl.shape(lambda x, y, nx=nx: sd_box(x, y, 22.0, nx, 6.8, 2.0, 1.0), (14, nx - 3, 30, nx + 3), bevel=1.6,
                     top=2.4, z=2.7)
        pl.build(s, s)
        pl.draw(img, BAMBOO, shade=0.55, offset=(1.0, 1.5), blur=0.9, spec=0.3, gloss=20, gain=1.15, tone=lambda x, y: tone(x, y) - 0.06,
                mapping=mp)
        # cord bound where they cross
        lf = Forge()
        for k in range(7):
            t = k / 6.0
            lf.bar([(15.5, 15.5 + 13.0 * t), (28.5, 15.5 + 13.0 * t + 2.0)], 1.0, 1.0, 3.9)
            lf.bar([(15.5 + 13.0 * t, 15.5), (15.5 + 13.0 * t + 2.0, 28.5)], 1.0, 1.0, 4.2)
        lf.build(s, s)
        lf.draw(img, CORD, shade=0.5, offset=(0.8, 1.1), blur=0.7, spec=0.35, gloss=18, mapping=mp)
        # the tiki face: a small shield of dark wood on the binding
        fx, fy = 22.0, 22.0
        fc = Forge()
        fc.shape(lambda x, y: sd_box(x, y, fx, fy, 7.2, 8.0, 3.0), (fx - 8, fy - 9, fx + 8, fy + 9), bevel=2.4, top=2.0, z=4.2)
        fc.shape(lambda x, y: sd_segment(x, y, fx - 6.0, fy - 3.0, fx + 6.0, fy - 3.0) - 1.3, (fx - 8, fy - 6, fx + 8, fy),
                 bevel=1.2, top=1.4, z=6.0)
        fc.build(s, s)
        fc.draw(img, TIKI, shade=0.55, offset=(0.9, 1.2), blur=0.7, spec=0.3, gloss=18, mapping=mp)
        for ex in (-3.2, 3.2):
            tint_in(img, ins(lambda x, y, ex=ex: cover(math.hypot(x - fx - ex, y - fy + 0.2) - 1.7, 0.7)), (0.02, 0.04, 0.03), 0.95,
                    ref=0.3)
            tint_in(img, ins(lambda x, y, ex=ex: cover(math.hypot(x - fx - ex, y - fy + 0.2) - 0.7, 0.6)), MOJO_C, 0.95, ref=0.3)
        tint_in(img, ins(lambda x, y: rect_in(x, y, fx - 3.6, fy + 3.2, fx + 3.6, fy + 5.0, 0.6)), BONE_C, 0.95, ref=0.3)
        tint_in(img, ins(lambda x, y: rect_in(x, y, fx - 6.4, fy - 6.4, fx + 6.4, fy - 5.2, 0.4)), VOODOO_C, 0.9, ref=0.3)
        img.save(name)


# --- Emblem and glow ------------------------------------------------------------------------------------------------
# crest.png 128 x 128: this theme's own emblem: the carved voodoo mask (the engine's, its two tusks upturned, its eyes lit
# mojo green) in a ring of lashed bamboo studded with bone beads; centred (64, 64), 108 across.

def crest():
    s = 128
    cx, cy, R = 64.0, 64.0, 58.0
    img = Image(s, s)
    tone, bump = bamboo_tone(72501, s, s, 4.0, 4.0)
    ring = Forge()
    ring.shape(lambda x, y: abs(math.hypot(x - cx, y - cy) - (R - 5.0)) - 5.0, (cx - R - 2, cy - R - 2, cx + R + 2, cy + R + 2),
               bevel=5.0, top=3.6, bump=bump)
    ring.build(s, s)
    ring.draw(img, BAMBOO, shade=0.65, offset=(1.5, 2.0), blur=1.3, spec=0.3, gloss=20, gain=1.15, tone=tone)
    disc = Forge()
    disc.shape(lambda x, y: math.hypot(x - cx, y - cy) - (R - 9.0), (cx - R, cy - R, cx + R, cy + R), bevel=1.0, top=0.1, z=-0.2)
    disc.build(s, s)
    disc.draw(img, VOODOO, shade=0.0, spec=0.05, gloss=10,
              tone=lambda x, y: -0.5 + 0.1 * math.hypot(x - cx, y - cy) / R)
    # lashings at the compass points and bone beads between
    L = Forge()
    for k in range(8):
        a = math.radians(k * 45.0 + 22.5)
        px, py = cx + math.cos(a) * (R - 5.0), cy + math.sin(a) * (R - 5.0)
        tx, ty = -math.sin(a), math.cos(a)
        nx, ny = math.cos(a), math.sin(a)
        for j in range(-2, 3):
            q = j * 1.9
            L.bar([(px + tx * q - nx * 4.9, py + ty * q - ny * 4.9), (px + tx * q + nx * 4.9, py + ty * q + ny * 4.9)], 0.9, 0.9, 3.5)
    L.build(s, s)
    L.draw(img, CORD, shade=0.5, offset=(0.8, 1.1), blur=0.7, spec=0.35, gloss=18)
    B = Forge()
    for k in range(8):
        a = math.radians(k * 45.0)
        B.dome(cx + math.cos(a) * (R - 5.0), cy + math.sin(a) * (R - 5.0), 2.9, 3.4)
    B.build(s, s)
    B.draw(img, BONE, shade=0.5, offset=(0.8, 1.1), blur=0.6, spec=0.7, gloss=24)
    m = resample(mask_full(), 96, 96, 4)
    # a glow behind the mask, then the mask
    glow_at(img, cx, cy + 2, 22.0, 0.18, MOJO_C, cut=44.0)
    paste(img, m, 16, 14)
    return img.save("crest.png")


def glow():
    s = 128
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 64, y + 0.5 - 64)
            img.a[y * s + x] = math.exp(-(d / 26.0) ** 2) * (1 - smoothstep(52.0, 62.0, d))
    return img.save("glow.png")


# --- The tiki totem, the torch, the frog at the foot ------------------------------------------------------------------
# tiki.png 128 x 128: the voodoo mask (small) on a bamboo stake rising to the file's foot, banded with cord, bone and purple;
# tiki_eyes.png its eyes' glow alone (white, soft). torch.png 64 x 128: a bamboo torch on a stake, a lashed cup at its top
# (y 40 to 62); flame.png 64 x 64 the flame in its own colours, its foot at y 60 (it sits on the cup). frog_sit.png and
# frog_eyes.png 64 x 64: the hex's frog, waiting, drawn with its lids shut, and its open eyes alone (Blink hides them).

TIKI_K = 100.0 / 256.0


def tiki():
    img = Image(128, 128)
    c = Ctx(128, 128)
    # the stake: a bamboo post, a pointed foot, node collars, a band of purple and bone
    tone, bump = bamboo_tone(72601, 128, 128, 3.0, 16.0)
    f = Forge()
    f.shape(lambda x, y: sd_box(x, y, 64.0, 150.0, 11.0, 80.0, 0.0), (53, 70, 75, 129), bevel=10.0, top=7.0, bump=bump)
    for ny in (92.0, 112.0):
        f.shape(lambda x, y, ny=ny: sd_box(x, y, 64.0, ny, 12.5, 2.4, 1.0), (50, ny - 3, 78, ny + 3), bevel=1.8, top=3.2, z=4.2)
    c.img = img
    c.draw(f, BAMBOO, tone=tone, shade=0.55, offset=(1.2, 1.6), blur=1.0, spec=0.3, gloss=20, gain=1.15)
    L = Forge()
    for ny in (92.0, 112.0):
        thong_wrap(L, 64.0, 11.4, ny + 3.0, ny + 9.0, 6.0, 3, slant=1.6, w=0.95)
    c.draw(L, CORD, shade=0.5, offset=(0.8, 1.1), blur=0.7, spec=0.35, gloss=18)
    c.tint(lambda x, y: rect_in(x, y, 52.0, 79.0, 76.0, 84.0, 0.0), VOODOO_C, 0.92, ref=0.3)
    for k in range(5):
        px = 56.0 + k * 4.0
        c.tint(lambda x, y, px=px: cover(sd_segment(x, y, px, 80.0, px + 2.0, 83.0) - 0.7, 0.6), BONE_C, 0.9, ref=0.3,
               box=(px - 2, 78, px + 4, 85))
    m = resample(mask_full(), 100, 100, 4)
    paste(img, m, 14, 2)
    return img.save("tiki.png")


def tiki_eyes():
    img = white(128, 128)
    e = resample(load("mask_eyes.png"), 100, 100, 4)
    for y in range(e.h):
        for x in range(e.w):
            i = y * e.w + x
            if e.a[i] > 0:
                img.a[(y + 2) * 128 + x + 14] = e.a[i]
    return img.save("tiki_eyes.png")


def torch():
    w, h = 64, 128
    img = Image(w, h)
    c = Ctx(w, h)
    c.img = img
    tone, bump = bamboo_tone(72701, w, h, 3.0, 14.0)
    f = Forge()
    f.shape(lambda x, y: sd_box(x, y, 32.0, 200.0, 5.4, 150.0, 0.0), (26, 56, 38, 129), bevel=5.2, top=3.6, bump=bump)
    f.shape(lambda x, y: sd_box(x, y, 32.0, 96.0, 7.0, 2.2, 1.0), (24, 93, 40, 99), bevel=1.6, top=2.4, z=2.4)
    # the cup: bamboo flaring up to a lashed rim; an oily rag inside
    cup = poly([(26.0, 62.0), (22.0, 42.0), (42.0, 42.0), (38.0, 62.0)])
    f.shape(cup[0], (20, 40, 44, 64), bevel=3.0, top=3.0, z=0.4)
    c.draw(f, BAMBOO, tone=tone, shade=0.55, offset=(1.2, 1.6), blur=1.0, spec=0.3, gloss=20, gain=1.15)
    L = Forge()
    for y in (47.0, 51.0, 55.0):
        L.bar([(24.0 + (y - 42) * 0.2, y), (40.0 - (y - 42) * 0.2, y + 1.5)], 1.0, 1.0, 3.6)
    c.draw(L, CORD, shade=0.5, offset=(0.8, 1.1), blur=0.7, spec=0.35, gloss=18)
    c.tint(lambda x, y: rect_in(x, y, 26.0, 40.0, 38.0, 43.0, 0.5) * cover(sd_ell_rot(x, y, 32.0, 42.5, 10.5, 3.0) , 0.8),
           (0.05, 0.03, 0.02), 0.95, ref=0.3)
    glow_at(img, 32.0, 43.0, 4.0, 0.7, (1.0, 0.55, 0.12), cut=9.0)
    return img.save("torch.png")


def flame():
    w, h = 64, 64
    img = Image(w, h)
    cx = 32.0
    nz = Noise(72801, 8, 8)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            t = clamp((60.0 - Y) / 52.0)
            wd = 11.0 * math.sin(math.pi * clamp(t * 0.9 + 0.1)) ** 0.8 * (1 - t) ** 0.35 + 0.0
            sway = 3.0 * math.sin(t * 3.1) + 2.0 * nz.at(Y / 9.0, 1.5)
            d = abs(X - cx - sway * t) - wd * (0.85 + 0.2 * nz.at(Y / 6.0, 3.3))
            if Y > 62 or Y < 4:
                continue
            a = cover(d, 1.4) * (1 - smoothstep(0.78, 1.0, t))
            if a <= 0:
                continue
            heat = clamp(1.0 - abs(X - cx - sway * t) / max(wd, 0.5) * 0.9 - t * 0.25)
            col = ramp(TORCH, 0.35 + 0.65 * heat)
            img.over(y * w + x, col, a)
    # a faint warm halo
    for y in range(h):
        for x in range(w):
            d = math.hypot(x + 0.5 - cx, y + 0.5 - 44.0)
            g = 0.22 * math.exp(-(d / 14.0) ** 2)
            if g > 0.004:
                i = y * w + x
                if img.a[i] < 1:
                    keep = (img.r[i], img.g[i], img.b[i], img.a[i])
                    img.r[i], img.g[i], img.b[i], img.a[i] = 1.0, 0.55, 0.15, g
                    if keep[3] > 0:
                        img.over(i, keep[:3], keep[3])
    return img.save("flame.png")


def frog_small(mode):
    big = Image(128, 128)
    k, ox, oy = 1.4, 61.0, 91.0
    smp = frog_sampler(POSES["sit"], mode)

    def sample(x, y):
        return smp((x - 64.0) / k + ox, (y - 64.0) / k + oy)

    sc = lambda *a: None
    shade_surface(big, 0, 0, 128, 128, lambda x, y: _scale_d(sample(x, y), k), depth=1.05 / 1.0, gain=1.05, spec=0.5, gloss=22)
    return down2(big)


def _scale_d(t, k):
    d, z, c, s = t
    return d * k, z * k * 0.9, c, s


def frog_sit():
    return frog_small("closed").save("frog_sit.png")


def frog_eyes():
    return frog_small("eyes").save("frog_eyes.png")


# --- Lights ---------------------------------------------------------------------------------------------------------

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


def leaf():
    """leaf.png 32 x 32 in its own colours: a jungle leaf drifting, a midrib and veins, lit from the top left."""
    s = 32
    img = Image(s, s)
    ang = 38.0
    pts = feather_like(5.0, 26.0, 27.0, 6.0, 7.0, 14)
    sd, box = poly(pts)

    def sample(x, y):
        d = sd(x, y)
        rim = max(0.0, -d)
        z = 1.6 * math.sqrt(rim)
        lx, ly = local(x, y, 16.0, 16.0, -ang)
        ribd = abs(ly)
        vein = abs(((lx + 40.0) % 4.2) - 2.1)
        z += 0.5 * cover(ribd - 0.5, 0.7) * 0 + 0.7 * (1 - clamp(ribd / 1.2))
        col = mix((0.13, 0.42, 0.22), (0.4, 0.75, 0.3), clamp(0.5 + ly / 14.0))
        col = mix(col, (0.55, 0.85, 0.4), 0.5 * cover(ribd - 0.45, 0.6))
        col = mix(col, (0.08, 0.28, 0.15), 0.35 * (1 - smoothstep(0.0, 0.6, abs(vein - 1.0))) * (1 - cover(ribd - 0.5, 0.6)))
        return d, z, col, 0.4

    shade_surface(img, 0, 0, s, s, sample, depth=1.0, gain=1.0, spec=0.3, gloss=18)
    return img.save("leaf.png")


# --- Controls -------------------------------------------------------------------------------------------------------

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
        b.draw(img, rim, shade=0.35, offset=(0.5, 0.8), blur=0.6, spec=0.5, gloss=22)
    return img


TAB_PTS = (bezier((1.0, 16.0), (3.5, 8.0), (9.0, 2.5), (17.0, 1.0), 12) + [(127.0, 1.0), (127.0, 31.0), (17.0, 31.0)]
           + bezier((17.0, 31.0), (9.0, 29.5), (3.5, 24.0), (1.0, 16.0), 12)[1:-1])
TAB_OUTER = poly(TAB_PTS)[0]


def tabs():
    gr = Noise(72901, 32, 8)
    for name, sel in (("tab.png", False), ("tab_selected.png", True)):
        def tone(x, y, sel=sel):
            return (0.0 if sel else -0.06) + 0.06 * gr.fbm(x / 8, y / 8, 2) - 0.06 * (y - 16) / 16

        img = plate(VOODOO if sel else TIKID, TAB_OUTER, tone=(lambda x, y: tone(x, y) - 0.2) if sel else tone,
                    rim=BAMBOO, rim_w=1.3, bevel=2.2)
        cap = Forge()
        cap.shape(lambda x, y: max(TAB_OUTER(x, y), x - 14.0), (0, 0, 15, 32), bevel=2.0, top=1.6,
                  bump=lambda x, y: 0.3 * gr.fbm(x / 2, y / 6, 2))
        cap.build(128, 32)
        cap.draw(img, BAMBOO, shade=0.3, offset=(0.8, 0.8), blur=0.7, spec=0.3, gloss=18, gain=1.1,
                 tone=lambda x, y: -0.1)
        lf = Forge()
        for k in range(3):
            lf.bar([(13.0 + k * 1.8 - 1.8, 2.0), (14.5 + k * 1.8 - 1.8, 30.0)], 0.8, 0.8, 1.6)
        lf.build(128, 32)
        lf.draw(img, CORD, shade=0.4, offset=(0.6, 0.8), blur=0.5, spec=0.35, gloss=18)
        if sel:
            tint_in(img, lambda x, y: cover(abs(y - 25.5) - 1.1, 0.7) * (1 - smoothstep(118.0, 126.0, x)) * smoothstep(17.0, 20.0, x),
                    MOJO_C, 0.95, ref=0.3)
            bd = Forge()
            bd.dome(7.0, 16.0, 2.8, 2.2)
            bd.build(128, 32)
            bd.draw(img, MOJO, shade=0.5, offset=(0.6, 0.9), blur=0.5, spec=0.7, gloss=24)
        else:
            for k in range(0, 14):
                px = 22.0 + k * 7.5
                tint_in(img, lambda x, y, px=px: cover(abs(x - px) - 1.1, 0.6) * cover(abs(y - 25.5) - 0.7, 0.6), (0.4, 0.3, 0.16),
                        0.5, box=(px - 3, 22, px + 3, 29), ref=0.3)
        img.save(name)


BUTTON_OUTER = convex_sdf([(0.5, 8.0), (8.0, 0.5), (120.0, 0.5), (127.5, 8.0), (127.5, 24.0), (120.0, 31.5),
                           (8.0, 31.5), (0.5, 24.0)])[0]


def buttons():
    def rows(y):
        return -0.1 * (y - 16) / 16 + 0.05 * smoothstep(13.0, 12.0, y)

    gr = Noise(73001, 16, 4)
    for name, material, lift, rim, rim_w, band in (("button.png", BAMBOOG, -0.12, BAMBOO, 2.0, True),
                                                   ("button_plain.png", TIKID, 0.0, BAMBOO, 1.4, False),
                                                   ("button_danger.png", BLOOD, -0.2, TIKID, 1.8, True)):
        img = plate(material, BUTTON_OUTER, tone=lambda x, y, lift=lift: rows(y) + lift + 0.03 * gr.fbm(0.5, y / 3, 2), rim=rim,
                    rim_w=rim_w, dark_bevel=0.4)
        if band:
            c1, c2 = (BONE_C, VOODOO_C) if name == "button.png" else (BONE_C, (0.95, 0.6, 0.3))
            tint_in(img, lambda x, y: cover(abs(y - 16.0) - 1.1, 0.6), c2, 0.85, ref=0.3)
            tint_in(img, lambda x, y: cover(abs(y - 13.0) - 0.5, 0.6) + cover(abs(y - 19.0) - 0.5, 0.6), c1, 0.75, ref=0.3)
        g = Forge()
        for cx in (6.2, 121.8):
            g.dome(cx, 16.0, 2.4, 1.0)
        g.build(128, 32)
        g.draw(img, BONE if band else CORD, shade=0.45, offset=(0.4, 0.6), blur=0.5, spec=0.6, gloss=26)
        img.save(name)


def line():
    w, h = 64, 16
    img = white(w, h)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            d = abs(Y - 8.0)
            a = cover(d - 1.0, 0.6) + 0.45 * math.exp(-(d / 2.4) ** 2)
            for c in (16.0, 48.0):
                dd = abs(X - c) * 0.8 + abs(Y - 8.0) * 1.0
                a += cover(dd - 3.2, 0.7) + 0.35 * math.exp(-(dd / 3.4) ** 2)
            img.a[y * w + x] = clamp(a)
    return img.save("line.png")


def edge():
    w, h = 64, 16
    img = white(w, h)
    n1, n2 = Noise(73101, 16, 4), Noise(73102, 32, 8)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            depth = 5.0 + 4.0 * n1.fbm(X / 4, 0.5, 2)
            a = clamp(1 - Y / depth) ** 1.4 * (0.8 + 0.2 * n2.fbm(X / 2, Y / 2, 2))
            a += 0.25 * math.exp(-(Y / (depth * 1.4)) ** 2)
            img.a[y * w + x] = clamp(a) * (1 - smoothstep(10.0, 15.5, Y))
    return img.save("edge.png")


# --- Smoke and glyphs -----------------------------------------------------------------------------------------------

def smoke():
    """smoke.png 128 x 128 white: a billowing puff, soft, its edge rolling: round lobes, a darker core left to the tint."""
    s = 128
    img = white(s, s)
    rng = random.Random(73201)
    lobes = [(64.0, 64.0, 30.0)]
    for k in range(7):
        a = k / 7.0 * TAU + rng.uniform(-0.3, 0.3)
        r = rng.uniform(16.0, 24.0)
        lobes.append((64.0 + math.cos(a) * rng.uniform(16.0, 26.0), 64.0 + math.sin(a) * rng.uniform(16.0, 26.0), r))
    nz = Noise(73202, 16, 16)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            v = 0.0
            for (lx, ly, lr) in lobes:
                d = math.hypot(X - lx, Y - ly)
                v = max(v, math.exp(-(d / lr) ** 2 * 1.6))
            v *= 0.82 + 0.3 * nz.fbm(X / 16.0, Y / 16.0, 3)
            r = math.hypot(X - 64.0, Y - 64.0)
            img.a[y * s + x] = clamp(v * 0.85) * (1 - smoothstep(48.0, 62.0, r))
    return img.save("smoke.png")


def hexglyph():
    """hexglyph.png 256 x 64 white: four voodoo glyphs side by side, each in a 64 square, a hot core and a soft glow: a
    spiral, a diamond with a dot and ticks, an eye, a fork of tusks."""
    img = white(256, 64)
    lines = []
    sp = []
    for i in range(0, 61):
        t = i / 60.0
        a = t * 3.2 * TAU
        r = 3.0 + t * 20.0
        sp.append((32.0 + r * math.cos(a), 32.0 + r * math.sin(a)))
    lines.append([sp])
    dia = [(32, 8), (52, 32), (32, 56), (12, 32), (32, 8)]
    ticks = [[(32, 2), (32, 8)], [(58, 32), (52, 32)], [(32, 62), (32, 56)], [(6, 32), (12, 32)],
             [(32, 28), (32, 36)], [(28, 32), (36, 32)]]
    lines.append([[(64.0 + p[0], p[1]) for p in dia]] + [[(64.0 + p[0], p[1]) for p in t] for t in ticks])
    lid1 = bezier((8, 34), (22, 14), (42, 14), (56, 34), 18)
    lid2 = bezier((8, 34), (22, 54), (42, 54), (56, 34), 18)
    ir = circle_pts(32.0, 34.0, 8.0, 24)
    lines.append([[(128.0 + p[0] - 0.0, p[1]) for p in lid1], [(128.0 + p[0], p[1]) for p in lid2],
                  [(128.0 + p[0], p[1]) for p in ir], [(128.0 + 32.0, 6.0), (128.0 + 32.0, 14.0)]])
    prong_l = bezier((32, 58), (30, 40), (14, 34), (12, 8), 18)
    prong_r = bezier((32, 58), (34, 40), (50, 34), (52, 8), 18)
    lines.append([[(192.0 + p[0], p[1]) for p in prong_l], [(192.0 + p[0], p[1]) for p in prong_r],
                  [(192.0 + 32.0, 58.0), (192.0 + 32.0, 18.0)], [(192.0 + 24.0, 46.0), (192.0 + 40.0, 46.0)]])
    for k, strokes in enumerate(lines):
        ln = Lines(margin=14.0)
        cx = k * 64.0 + 32.0
        for pts in strokes:
            ln.add([(cx + (px_ - cx) * 0.78, 32.0 + (py_ - 32.0) * 0.78) for px_, py_ in pts])
        ln.build(256, 64)
        glow_paint(img, ln.dist, box=(k * 64, 0, k * 64 + 64, 64), core=1.0, halo=3.4, halo_a=0.5)
    return img.save("hexglyph.png")




# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "frame.png": (64, 256), "frame_outer.png": (64, 256), "top.png": (256, 64),
         "base.png": (256, 32), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64), "corner_bl.png": (64, 64),
         "corner_br.png": (64, 64), "crest.png": (128, 128), "glow.png": (128, 128), "tiki.png": (128, 128),
         "tiki_eyes.png": (128, 128), "torch.png": (64, 128), "flame.png": (64, 64), "frog_sit.png": (64, 64),
         "frog_eyes.png": (64, 64), "mote.png": (32, 32), "glint.png": (32, 32), "ember.png": (32, 32),
         "leaf.png": (32, 32), "tab.png": (128, 32), "tab_selected.png": (128, 32), "button.png": (128, 32),
         "button_plain.png": (128, 32), "button_danger.png": (128, 32), "edge.png": (64, 16), "line.png": (64, 16),
         "mask.png": (256, 256), "jaw.png": (256, 128), "mask_eyes.png": (256, 256), "smoke.png": (128, 128),
         "spark.png": (32, 32), "hexglyph.png": (256, 64), "frog.png": (512, 128)}

WHITE = ["glow.png", "tiki_eyes.png", "mote.png", "glint.png", "ember.png", "edge.png", "line.png", "smoke.png",
         "spark.png", "hexglyph.png", "mask_eyes.png"]


def check_white(name):
    w, h, px = read_rgba(name)
    worst = max(255 - min(p[0], p[1], p[2]) for p in px)
    ok = worst == 0
    print("  white %-16s darkest channel %d below white%s" % (name, worst, "" if ok else "  <-- FAILS"))
    return ok


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("frame.png", (False,)), ("frame_outer.png", (False,)),
                       ("top.png", (True,)), ("base.png", (True,)), ("line.png", (True,)), ("edge.png", (True,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "glow.png", "mote.png", "glint.png", "ember.png", "leaf.png", "corner_tl.png", "corner_tr.png",
                 "corner_bl.png", "corner_br.png", "mask.png", "mask_eyes.png", "smoke.png", "spark.png", "flame.png",
                 "frog_sit.png", "frog_eyes.png"):
        ok &= check_edges(name, ())
    for name, sides in (("top.png", ("left", "right")), ("base.png", ("left", "right")),
                        ("frame.png", ("top", "bottom")), ("frame_outer.png", ("top", "bottom")),
                        ("line.png", ("left", "right")), ("edge.png", ("left", "right", "top")),
                        ("tiki.png", ("bottom",)), ("tiki_eyes.png", ("bottom",)), ("torch.png", ("bottom",)),
                        ("jaw.png", ("top",)), ("hexglyph.png", ())):
        ok &= check_edges(name, sides)
    for name in ("corner_tl.png", "corner_tr.png", "corner_bl.png", "corner_br.png"):
        w, h, px = read_rgba(name)
        lo, hi = int(CORNER_LO) + 1, int(CORNER_HI) - 1
        least = min(px[y * w + x][3] for y in range(lo, hi) for x in range(lo, hi))
        good = least == 255
        print("  solid %-15s least alpha inside %d..%d: %d%s" % (name, lo, hi, least, "" if good else "  <-- FAILS"))
        ok &= good
    for name in ("button_plain.png", "button.png", "button_danger.png"):
        ok &= check_middle(name)
    for name in WHITE:
        ok &= check_white(name)
    col, lu, cov = stats("body.png")
    good = 0.1 < lu < 0.24 and cov > 0.99 and all(abs(col[c] - BODY_MEAN[c]) < 0.01 for c in range(3))
    print("  body.png  mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
        col[0], col[1], col[2], lu, cov, "" if good else "  <-- FAILS"))
    ok &= good
    for name in ("tab.png", "tab_selected.png", "button_plain.png", "button.png", "button_danger.png"):
        col, lu, cov = stats(name)
        good = lu < 0.42 and cov > 0.85
        print("  plate %-17s mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
            name, col[0], col[1], col[2], lu, cov, "" if good else "  <-- FAILS"))
        ok &= good
    # each of the frog's four poses holds something, nothing crosses into the next, its feet stand near y 120
    w, h, px = read_rgba("frog.png")
    for k in range(4):
        x0 = 128 * k
        have = sum(px[y * w + x][3] for y in range(h) for x in range(x0 + 2, x0 + 126)) / 255
        edge_ = max(px[y * w + x][3] for y in range(h) for x in (x0, x0 + 127))
        edge_ = max(edge_, max(px[y * w + x][3] for x in range(x0, x0 + 128) for y in (0, h - 1)))
        foot = max(y for y in range(h) for x in range(x0, x0 + 128) if px[y * w + x][3] > 128)
        good = have > 1500 and edge_ < 10 and 116 <= foot <= 126
        print("  frog.png pose %d: %d px drawn, edge alpha %d, lowest row %d%s" % (k, have, edge_, foot,
                                                                                  "" if good else "  <-- FAILS"))
        ok &= good
    # the jaw's lip row is where JAW_SHUT_Y puts it; the mask's mouth line is MOUTH_Y
    w, h, px = read_rgba("jaw.png")
    good = px[20 * w + 128][3] == 255 and px[2 * w + 128][3] < 40
    print("  jaw.png its lip begins by row 8 and is solid at row 20%s" % ("" if good else "  <-- FAILS"))
    ok &= good
    w, h, px = read_rgba("mask.png")
    good = px[(int(MOUTH_Y) + 14) * w + 128][3] == 255 and px[100 * w + 128][3] == 255
    print("  mask.png its mouth gap is drawn (dark, opaque) under the lip line%s" % ("" if good else "  <-- FAILS"))
    ok &= good
    # the hex glyphs: four cells, each holds something
    w, h, px = read_rgba("hexglyph.png")
    for k in range(4):
        have = sum(px[y * w + x][3] for y in range(h) for x in range(k * 64, k * 64 + 64)) / 255
        good = have > 120
        print("  hexglyph.png glyph %d: %d px lit%s" % (k, have, "" if good else "  <-- FAILS"))
        ok &= good
    return ok


MAKERS = [frog, mask, jaw, mask_eyes, body, frame, top, base, corners, crest, glow, tiki, tiki_eyes, torch, flame,
          frog_sit, frog_eyes, mote, glint, spark, ember, leaf, tabs, buttons, line, edge, smoke, hexglyph]


def main():
    os.makedirs(OUT, exist_ok=True)
    only = set(sys.argv[1:])
    if "mask_preview" in only:
        mask_preview(os.environ["PREV"])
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
