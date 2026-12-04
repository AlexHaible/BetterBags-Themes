#!/usr/bin/env python3
# Makes the Races - Blood Elf theme's art (a BetterBags Next theme): Silvermoon City, its "radiant white stone ... adorned
# with crimson tapestry" and "majestic spires", the floating mana crystals that power its floating spires, the magic
# brooms that sweep its streets, and the phoenix, the blood elves' blazon (warcraft.wiki.gg). Filigree, sunbursts and
# gold leaf are the brief's. Everything drawn here is this theme's own design in that spirit, no crest or game art copied.
# A deep crimson lacquer for the body with a faint gold damask of flame-leaves; slender white marble pilasters inlaid with
# gold filigree and set with rubies down each side, each side its own drawing; a marble band of gold scrolls and sunburst
# medallions along the top and a thin gold band along the bottom; the emblem, a gold phoenix rising in a sunburst on a
# crimson roundel in a marble rim; a ring of six floating mana crystals; an arcane broom; a verdant sphere in two gold
# rings; a floating mana crystal; solid marble corner blocks with a ruby rosette; crimson tabs and buttons rimmed in
# gold. The engine's art: a phoenix of fire in a four-frame wingbeat (in its own colours), its fire trail, a rune line, a spark,
# a band of rising flames, a char edge, an ember, a fragment of gold leaf, a field of hammered gold leaf and the sunwell's
# radiance. Light (glow, sphere_glow, mote, glint, trail, line, spark, flame, edge, ember, radiance) is white, its shape
# in the alpha, so the theme tints it; everything else is in its own colours. Lit from the top left: metal, stone and gems
# are height fields, coverage supersampled 4 x 4 at the edges, and shaded. Every random source is seeded: runs are
# byte-identical. Standard library only; the shared drawing helpers (PNG, height fields, checks) are
# tools/next_kultiran.py's, copied (by way of tools/next_earthen.py). Run from the addon's root:
#   python3 tools/next_bloodelf.py              (everything, then the checks)
#   python3 tools/next_bloodelf.py body crest   (only those)
#   python3 tools/next_bloodelf.py preview      (ASCII previews of the shapes, from the files written)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "BloodElf")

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



# --- Materials ------------------------------------------------------------------------------------------------------
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55: a deep crimson lacquer, radiant white marble (cream
# lit to near white), Silvermoon gold, a mana-blue crystal, ruby, and the phoenix's fire (deep red at its coolest, through
# orange and gold to a white-gold core).

BODY_MEAN = (0.16, 0.035, 0.045)
CRIMSON = [(0.0, (0.03, 0.004, 0.006)), (0.3, (0.1, 0.018, 0.024)), (0.55, (0.2, 0.04, 0.05)),
           (0.8, (0.38, 0.08, 0.09)), (1.0, (0.7, 0.26, 0.24))]
MARBLE = [(0.0, (0.3, 0.27, 0.25)), (0.3, (0.6, 0.57, 0.53)), (0.55, (0.88, 0.85, 0.8)), (0.8, (0.96, 0.94, 0.9)),
          (1.0, (1.0, 0.99, 0.97))]
GOLD = [(0.0, (0.16, 0.08, 0.02)), (0.3, (0.5, 0.33, 0.1)), (0.55, (0.95, 0.76, 0.36)), (0.8, (1.0, 0.88, 0.5)),
        (1.0, (1.0, 0.96, 0.72))]
GOLD_HI = [(0.0, (0.22, 0.12, 0.03)), (0.3, (0.62, 0.43, 0.14)), (0.55, (1.0, 0.84, 0.44)), (0.8, (1.0, 0.92, 0.6)),
           (1.0, (1.0, 0.98, 0.84))]
BRASS = GOLD
SHADE = (0.03, 0.005, 0.008)
GOLD_C = (0.95, 0.76, 0.36)
SUN = (1.0, 0.9, 0.6)
MANA = (0.45, 0.75, 1.0)
RUBY = (1.0, 0.16, 0.22)
FEL = (0.5, 0.95, 0.4)
FIRE = [(0.0, (0.42, 0.03, 0.02)), (0.22, (0.78, 0.1, 0.03)), (0.45, (0.98, 0.33, 0.05)), (0.65, (1.0, 0.6, 0.14)),
        (0.82, (1.0, 0.82, 0.38)), (1.0, (1.0, 0.98, 0.86))]


def gem(c):
    """A cut gem's ramp from its colour: deep in its shadow, near white where it catches the light."""
    return [(0.0, tuple(v * 0.06 for v in c)), (0.3, tuple(v * 0.26 for v in c)), (0.55, tuple(v * 0.6 for v in c)),
            (0.8, mix(c, (1, 1, 1), 0.2)), (1.0, mix(c, (1, 1, 1), 0.78))]


# --- Gems -----------------------------------------------------------------------------------------------------------
# A brilliant seen from above: an octagonal girdle (r its half width across the flats, sy its height over its width, rot
# where its first corner points), its crown the lowest of two rings of planes (eight bezel facets from the flats, eight
# star facets from the corners, steeper) under a flat table. Each facet shaded from its own plane, a little lighter or
# darker than its neighbours (as cut stones are), a thin dark line where two facets meet, a dark rim at the girdle, a hot
# highlight to the top left and a faint refraction to the bottom right.

COS8 = math.cos(math.radians(22.5))


def oct_pts(cx, cy, r, sy=1.0, rot=22.5):
    R = r / COS8
    return [(cx + R * math.cos(math.radians(rot + 45 * k)), cy + sy * R * math.sin(math.radians(rot + 45 * k)))
            for k in range(8)]


def oct_sdf(cx, cy, r, sy=1.0, rot=22.5):
    return convex_sdf(oct_pts(cx, cy, r, sy, rot))[0]


def draw_gem(img, cx, cy, r, colour=None, sy=1.0, rot=22.5, table=0.36, seed=0, hl=1.0, gain=1.5):
    mat = gem(colour)
    rng = random.Random(9000 + seed)
    jit = [rng.uniform(-0.1, 0.1) for _ in range(17)]
    planes = []
    for k in range(8):
        a = math.radians(rot + 22.5 + 45 * k)
        planes.append((math.cos(a), math.sin(a), r, 0.5))
    for k in range(8):
        a = math.radians(rot + 45 * k)
        planes.append((math.cos(a), math.sin(a), r * 0.84, 0.9))
    T = table * r
    hr = min(0.11 * r + 0.45, 2.4)
    hx, hy = cx - 0.36 * r, cy - 0.4 * r * sy

    def sample(x, y):
        dx, dy = x - cx, (y - cy) / sy
        g = -99.0
        bh, bf, second = T, 16, 99.0
        for i, (c, s, off, sl) in enumerate(planes):
            p = dx * c + dy * s
            if i < 8 and p - off > g:
                g = p - off
            h = sl * (off - p)
            if h < bh:
                second, bh, bf = bh, h, i
            elif h < second:
                second = h
        return g * min(1.0, sy), bf, second - bh

    def colour_at(x, y, g, f, gap):
        if f == 16:
            n = (0.0, 0.0, 1.0)
        else:
            c, s, off, sl = planes[f]
            n = norm3(sl * c, sl * s / sy, 1.0)
        t = 0.52 + (dot_l(n) - LIGHT[2]) * gain + jit[f]
        # Light coming back out through the facets turned from the lamp (a cut stone is never black on its far side).
        t += 0.6 * max(0.0, -(n[0] * LIGHT[0] + n[1] * LIGHT[1]))
        if f == 16:
            t += 0.04 - 0.2 * ((x - cx) + (y - cy)) / (2 * r)
        col = ramp(mat, t)
        k = (1 - 0.32 * math.exp(-(gap / 0.35) ** 2)) * (1 - 0.6 * math.exp(-max(0.0, -g) / (0.08 * r + 0.5)))
        sp = 0.55 * dot_h(n) ** 40
        return tuple(cc * k + sp for cc in col)

    R = r / COS8 + 1.5
    for y in range(max(0, int(cy - R * sy)), min(img.h, int(math.ceil(cy + R * sy)) + 1)):
        for x in range(max(0, int(cx - R)), min(img.w, int(math.ceil(cx + R)) + 1)):
            X, Y = x + 0.5, y + 0.5
            g, f, gap = sample(X, Y)
            if g > 1.2:
                continue
            if g < -1.2:
                col, cov = colour_at(X, Y, g, f, gap), 1.0
            else:
                acc, n = [0.0, 0.0, 0.0], 0
                for j in range(4):
                    for i in range(4):
                        sx, sy_ = X + (i + 0.5) / 4 - 0.5, Y + (j + 0.5) / 4 - 0.5
                        sg, sf, sgap = sample(sx, sy_)
                        if sg < 0:
                            c = colour_at(sx, sy_, sg, sf, sgap)
                            acc[0] += c[0]
                            acc[1] += c[1]
                            acc[2] += c[2]
                            n += 1
                if not n:
                    continue
                col, cov = (acc[0] / n, acc[1] / n, acc[2] / n), n / 16.0
            hot = hl * (0.95 * math.exp(-(math.hypot(X - hx, Y - hy) / hr) ** 2)
                        + 0.22 * math.exp(-(math.hypot(X - cx - 0.3 * r, Y - cy - 0.34 * r * sy) / (1.7 * hr)) ** 2))
            col = tuple(clamp(cc + (1 - cc) * clamp(hot)) for cc in col)
            img.over(y * img.w + x, col, cov)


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

class Fire:
    def __init__(self, w, h, seed, phase=0.0):
        self.w, self.h = w, h
        self.C = [0.0] * (w * h)
        self.H = [0.0] * (w * h)
        self.n = Noise(seed, 32, 32)
        self.phase = phase

    def stroke(self, pts, wf, hf, rag=0.35, soft=1.1, grain=5.0):
        L = [0.0]
        for i in range(1, len(pts)):
            L.append(L[-1] + math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]))
        tot = L[-1] or 1.0
        wmax = max(wf(i / 20) for i in range(21)) * (1 + rag) + soft + 1
        xs, ys = [p[0] for p in pts], [p[1] for p in pts]
        x0, x1 = max(0, int(min(xs) - wmax)), min(self.w, int(max(xs) + wmax) + 1)
        y0, y1 = max(0, int(min(ys) - wmax)), min(self.h, int(max(ys) + wmax) + 1)
        segs = [(pts[i - 1][0], pts[i - 1][1], pts[i][0], pts[i][1], L[i - 1], L[i]) for i in range(1, len(pts))]
        for y in range(y0, y1):
            Y = y + 0.5
            for x in range(x0, x1):
                X = x + 0.5
                best, bt = 1e9, 0.0
                for ax, ay, bx, by, la, lb in segs:
                    dx, dy = bx - ax, by - ay
                    ll = dx * dx + dy * dy
                    t = clamp(((X - ax) * dx + (Y - ay) * dy) / ll) if ll > 1e-9 else 0.0
                    e = (X - ax - dx * t) ** 2 + (Y - ay - dy * t) ** 2
                    if e < best:
                        best, bt = e, (la + (lb - la) * t) / tot
                d = math.sqrt(best)
                w = wf(bt)
                if w <= 0:
                    continue
                we = w * (1 + rag * self.n.fbm(X / grain + self.phase, Y / grain, 2))
                cov = clamp((we - d) / soft + 0.5)
                if cov <= 0:
                    continue
                heat = hf(bt) * (1 - 0.45 * clamp(d / max(we, 0.4)) ** 2)
                i = y * self.w + x
                self.C[i] = 1 - (1 - self.C[i]) * (1 - cov)
                hh = heat * min(1.0, cov * 1.6)
                if hh > self.H[i]:
                    self.H[i] = hh

    def disc(self, cx, cy, r, heat, rag=0.15, soft=1.1):
        self.stroke([(cx - 0.01, cy), (cx + 0.01, cy)], lambda t: r, lambda t: heat, rag=rag, soft=soft)

    def render(self, img, ox=0, oy=0, halo=3.2, halo_a=0.5, ramp_=None, edge_fade=6.0):
        ramp_ = ramp_ or FIRE
        w, h = self.w, self.h
        B = blur(self.C, w, h, halo)
        HB = blur(self.H, w, h, halo * 0.8)
        for y in range(h):
            for x in range(w):
                i = y * w + x
                c, hh = self.C[i], self.H[i]
                ha = halo_a * B[i]
                fade = smoothstep(0, edge_fade, min(x + 0.5, w - x - 0.5, y + 0.5, h - y - 0.5))
                a = max(c * (0.5 + 0.5 * smoothstep(0.0, 0.45, hh)), ha) * fade
                if a <= 0.002:
                    continue
                hc = hh if c > 0 else 0.0
                col = ramp(ramp_, max(hc, 0.6 * HB[i] / max(B[i], 1e-6) * 0.5))
                col = mix(ramp(ramp_, 0.2 * min(1, HB[i] * 3)), col, clamp(c * 1.4))
                img.over((oy + y) * img.w + ox + x, col, clamp(a))


# --- Phoenix --------------------------------------------------------------------------------------------------------
# The phoenix, 512 x 128: four 128 x 128 frames of a bird of fire seen from the side, flying left, a wingbeat (wings up,
# mid, down, mid). Its body a hot white-gold teardrop with a head, a short beak and a crest of three plumes; its near
# wing a leading edge and a fan of flame feathers (coverts and primaries) going gold at the root to red at the tips, the
# far wing a dimmer copy behind; four long plumes trailing to the right, waving a little from frame to frame.

PHX_BEATS = [(82.0, 46.0), (30.0, 42.0), (-68.0, 40.0), (50.0, 36.0)]
PHX_SHOULDER = (62.0, 60.0)


def wing(f, S, ang, length, hot=1.0, n_feathers=9):
    a = math.radians(ang)
    ux, uy = math.cos(a), -math.sin(a)
    # The trailing side: the perpendicular facing back, leaning back.
    tx, ty = -uy, ux
    if tx + 0.35 * ty < 0:
        tx, ty = -tx, -ty
    tx, ty = norm3(tx * 0.7 + 0.5, ty * 0.7, 0)[:2]
    fx, fy = -tx, -ty
    lead = bezier(S, (S[0] + ux * length * 0.3 + fx * 5, S[1] + uy * length * 0.3 + fy * 5),
                  (S[0] + ux * length * 0.72 + fx * 4, S[1] + uy * length * 0.72 + fy * 4),
                  (S[0] + ux * length, S[1] + uy * length), 20)

    def at(s):
        k = s * (len(lead) - 1)
        i = min(len(lead) - 2, int(k))
        return (lerp(lead[i][0], lead[i + 1][0], k - i), lerp(lead[i][1], lead[i + 1][1], k - i))

    # Primaries (long, from the outer half), then coverts (short, hotter) over them.
    for row, (n, lmul, wmul, hmul) in enumerate(((n_feathers, 1.0, 1.0, 1.0), (n_feathers - 2, 0.5, 1.15, 1.2))):
        for k in range(n):
            s = 0.1 + 0.9 * k / (n - 1)
            px, py = at(s)
            fl = (15 + 19 * s) * lmul
            dx, dy = tx * (1 - s * 0.45) + ux * s * 0.6, ty * (1 - s * 0.45) + uy * s * 0.6
            dl = math.hypot(dx, dy)
            dx, dy = dx / dl, dy / dl
            end = (px + dx * fl + 3, py + dy * fl)
            pts = bezier((px, py), (px + dx * fl * 0.4, py + dy * fl * 0.4), (px + dx * fl * 0.8 + 1.5, py + dy * fl * 0.8),
                         end, 12)
            w0 = (2.4 + 1.3 * (1 - s)) * wmul
            h0 = (0.86 - 0.3 * s) * hot * hmul
            f.stroke(pts, lambda t, w0=w0: w0 * (1 - t) ** 0.7 + 0.25 * t,
                     lambda t, h0=h0: lerp(h0, 0.1 * hot, t ** 0.8), rag=0.4)
    f.stroke(lead, lambda t: lerp(3.4, 1.0, t), lambda t: lerp(0.95, 0.55, t) * hot, rag=0.2)


def phoenix_frame(k):
    f = Fire(128, 128, 9101 + k, phase=k * 1.7)
    ang, length = PHX_BEATS[k]
    S = PHX_SHOULDER
    o = 4.0
    # The far wing, behind: a dimmer copy a little higher and turned.
    wing(f, (S[0] + 5, S[1] - 2), ang + 10, length * 0.85, hot=0.6, n_feathers=7)
    # Tail plumes, waving.
    for j in range(4):
        sway = math.sin(k * math.pi / 2 + j * 0.9) * 2.2
        y0 = 66 + j * 1.2
        pts = bezier((78, y0), (92, y0 - 6 + j * 3 + sway), (105, y0 + 4 + j * 4 - sway), (121, y0 - 4 + j * 6 + sway), 18)
        f.stroke(pts, lambda t, j=j: prof([(0, 3.4 - j * 0.3), (0.5, 2.2), (0.85, 1.4), (1.0, 0.1)], t),
                 lambda t: lerp(0.8, 0.12, t ** 0.7), rag=0.45)
    # Body: a teardrop from the head back to the rump, the chest fullest.
    body_pts = bezier((38 + o, 57), (48 + o, 57), (62 + o, 68), (82, 66), 18)
    f.stroke(body_pts, lambda t: prof([(0, 6.0), (0.12, 6.4), (0.35, 9.0), (0.7, 6.5), (1.0, 2.5)], t),
             lambda t: prof([(0, 1.0), (0.4, 1.0), (1.0, 0.7)], t), rag=0.12)
    # Crest: three plumes sweeping back from the head.
    for j in range(3):
        pts = bezier((38 + o, 52), (42 + o, 45 + j * 2), (49 + o, 41 + j * 3),
                     (57 + o + j * 3, 40 + j * 5 + math.sin(k + j) * 1.5), 12)
        f.stroke(pts, lambda t: lerp(2.0, 0.2, t), lambda t: lerp(0.9, 0.3, t), rag=0.3)
    # Beak.
    f.stroke([(33 + o, 56.5), (24.5 + o, 58.5)], lambda t: lerp(2.3, 0.3, t), lambda t: 0.85, rag=0.0, soft=0.9)
    # The near wing, over the body.
    wing(f, S, ang, length)
    return f


def phoenix():
    img = Image(512, 128)
    for k in range(4):
        f = phoenix_frame(k)
        f.render(img, ox=128 * k)
        # The eye: a small dark-red spot on the white-gold head.
        for y in range(52, 60):
            for x in range(35, 44):
                d = math.hypot(x + 0.5 - 39.0, y + 0.5 - 55.6)
                img.lighten(y * 512 + 128 * k + x, (0.45, 0.06, 0.02), 0.85 * cover(d - 1.0, 0.8))
    return img.save("phoenix.png")


# --- Filigree -------------------------------------------------------------------------------------------------------
# Art Nouveau scrolls as paths: curl() walks from a point along a heading, turning ever faster (its curvature rising
# from k0 to k1), so a stem eases into a tight spiral at its end. Drawn as thin round gold bars.

def curl(x, y, heading, length, k0, k1, sense=1, step=0.5):
    pts = [(x, y)]
    h, run = heading, 0.0
    while run < length:
        u = run / length
        h += sense * step * (k0 + (k1 - k0) * u * u)
        x, y = x + step * math.cos(h), y + step * math.sin(h)
        pts.append((x, y))
        run += step
    return pts


def mirror_x(pts, cx):
    return [(2 * cx - x, y) for x, y in pts]


def mirror_y(pts, cy):
    return [(x, 2 * cy - y) for x, y in pts]


def shift(pts, dx, dy):
    return [(x + dx, y + dy) for x, y in pts]


def ring_collet(m, cx, cy, r_in, r_out, z=0.7, bevel=0.9, top=0.9):
    m.shape(lambda x, y: max(math.hypot(x - cx, y - cy) - r_out, r_in - math.hypot(x - cx, y - cy)),
            (cx - r_out, cy - r_out, cx + r_out, cy + r_out), bevel=bevel, top=top, z=z, ridge=0.12)


def sunburst(m, cx, cy, r0, r1, r2, n=12, z=0.7, hw=None, rot=-90.0):
    """Rays round (cx, cy): from r0, the long ones to r1, the short to r2, each a ridged facet."""
    for k in range(n):
        a = math.radians(rot + 360.0 * k / n)
        L = r1 if k % 2 == 0 else r2
        w = hw if hw is not None else max(0.9, r0 * math.sin(math.pi / n) * 0.95)
        ux, uy, px, py = math.cos(a), math.sin(a), -math.sin(a), math.cos(a)
        m.facets([(cx + ux * r0 + px * w, cy + uy * r0 + py * w), (cx + ux * L, cy + uy * L),
                  (cx + ux * r0 - px * w, cy + uy * r0 - py * w), (cx + ux * (r0 - w), cy + uy * (r0 - w))],
                 bevel=0.5, top=0.5, z=z, ridge=0.45)


def marble_tone(seed, px, py, cell=4.0, amp=1.0):
    """Marble's veins on its ramp: thin soft grey lines where a slow noise crosses zero, a faint cloud between."""
    n, c = Noise(seed, px, py), Noise(seed + 1, px, py)

    def tone(x, y):
        v = n.fbm(x / cell, y / cell, 3)
        vein = math.exp(-(v / 0.035) ** 2) * 0.13 + math.exp(-(v / 0.12) ** 2) * 0.03
        return amp * (0.035 * c.fbm(x / cell, y / cell, 2) - vein)

    return tone


# --- Body -----------------------------------------------------------------------------------------------------------
# The body, 256 x 256, opaque, tiled both ways: a deep crimson lacquer with a velvet grain and a soft broad sheen, and a
# faint gold damask: an ogee lattice of fine lines, a flame-leaf (an Art Nouveau phoenix feather, its tip curling) in each
# lens and a small four-petal rosette where the lattice crosses, all barely lifted toward gold. Rescaled to BODY_MEAN.

def flame_leaf(cx, cy, s=1.0, flip=False):
    """The damask's leaf, about 18 across and 44 tall, upright, its tip curling to one side."""
    f = -1 if flip else 1

    def P(x, y):
        return (cx + f * x * s, cy + y * s)

    left = [P(*p) for p in bezier((0, 20), (-14, 8), (-10, -12), (3, -20), 16)]
    right = [P(*p) for p in bezier((0, 20), (12, 8), (11, -8), (3, -20), 16)]
    tip = [P(x, y) for x, y in curl(3, -20, math.radians(-120), 9, 0.15, 0.6, -1)]
    rib = [P(*p) for p in bezier((0, 16), (2, 6), (-2, -4), (2, -15), 12)]
    veins = []
    for k, yy in enumerate((8, 0, -8)):
        veins.append([P(*p) for p in bezier((0.5, yy + 1), (-3, yy - 1), (-5, yy - 3), (-7 + k, yy - 6), 6)])
        veins.append([P(*p) for p in bezier((0.5, yy + 1), (3, yy - 1), (5, yy - 3), (7 - k, yy - 6), 6)])
    return [left, right, tip, rib] + veins, left + right[::-1][1:-1]


def body():
    s = 256
    fine = Noise(9201, 64, 64)
    broad = Noise(9202, 4, 4)
    cloud = Noise(9203, 16, 16)
    L = Lines(margin=4)
    fills = []
    for i in range(4):
        for sgn in (1, -1):
            pts = [(64 * i + 32 + sgn * 22 * math.sin(TAU * y / 128), y) for y in [k * 2.0 for k in range(-4, 133)]]
            L.add_tiled(pts, 256, 256)
    for i in range(4):
        for j in range(4):
            cx, cy = 64 * i + 32, 64 * j + 64
            strokes, outline = flame_leaf(cx, cy, 0.95, flip=(i + j) % 2 == 1)
            for st in strokes:
                L.add_tiled(st, 256, 256)
            fills.append(outline)
            # A rosette where the lattice crosses: four small petals and a dot.
            rx, ry = 64 * i + 32, 64 * j
            for a in range(4):
                ang = math.radians(45 + 90 * a)
                tip = (rx + 6 * math.cos(ang), ry + 6 * math.sin(ang))
                L.add_tiled(bezier((rx, ry), (rx + 5 * math.cos(ang - 0.6), ry + 5 * math.sin(ang - 0.6)),
                                   (tip[0] + 1.5 * math.cos(ang + 1.2), tip[1] + 1.5 * math.sin(ang + 1.2)), tip, 8),
                            256, 256)
                L.add_tiled(bezier((rx, ry), (rx + 5 * math.cos(ang + 0.6), ry + 5 * math.sin(ang + 0.6)),
                                   (tip[0] + 1.5 * math.cos(ang - 1.2), tip[1] + 1.5 * math.sin(ang - 1.2)), tip, 8),
                            256, 256)
    L.build(s, s)
    base = []
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            sheen = 0.1 * broad.fbm((X + Y) / 64.0, (X - Y) / 64.0 + 3, 2)
            t = 0.55 + sheen + 0.035 * cloud.fbm(X / 16, Y / 16, 2) + 0.03 * fine.fbm(X / 4, Y / 4, 2)
            col = ramp(CRIMSON, t)
            d = L.dist(X, Y)
            # The damask: a fine gold line, a darker hair on its lower right (a pressed line, lit from the top left).
            g = 0.16 * cover(d - 0.45, 0.7) + 0.05 * math.exp(-(d / 1.6) ** 2)
            col = mix(col, (0.62, 0.42, 0.16), g)
            lo = L.dist(X - 0.8, Y - 0.8)
            col = tuple(c * (1 - 0.12 * cover(lo - 0.45, 0.7) * (1 - cover(d - 0.45, 0.7))) for c in col)
            base.append(col)
    # A faint wash of gold inside each leaf.
    for outline in fills:
        xs, ys = [p[0] for p in outline], [p[1] for p in outline]
        for y in range(int(min(ys)) - 1, int(max(ys)) + 2):
            for x in range(int(min(xs)) - 1, int(max(xs)) + 2):
                d = sd_poly(x + 0.5, y + 0.5, outline)
                a = 0.05 * cover(d, 1.2)
                if a > 0:
                    i = (y % s) * s + x % s
                    base[i] = mix(base[i], (0.55, 0.36, 0.14), a)
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    n = s * s
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / n)
        chans[c][:] = [b[c] * k for b in base]
    return img.save("body.png")


# --- Frame ----------------------------------------------------------------------------------------------------------
# The frame, 32 x 256, tiled down (down the bag's inner side, its edge on the left): a slender white marble pilaster
# (soft grey veins) between a gold rail along the bag's edge and a thin gold fillet inside; a gold-set ruby every 128,
# and between them a lyre of gold filigree: two stems swelling out from each ruby and meeting halfway at a bead, curls
# budding inward. frame_outer.png: the same for the outer side, its rail on the right, its height fields mirrored and
# shaded afresh, so it is still lit from the top left.

def frame_filigree(g, cx=16.5):
    for k in range(-1, 3):
        oy = 128 * k
        for side in (-1, 1):
            for top in (True, False):
                # From the ruby (at 64) down toward the bead at 128; mirrored up from the bead to the next ruby.
                stem = bezier((cx + side * 3.6, 72), (cx + side * 9.2, 86), (cx + side * 9.0, 112), (cx + side * 1.6, 124),
                              18)
                bud = curl(cx + side * 8.6, 94, math.radians(90 + side * 70), 13, 0.05, 0.75, -side)
                bud2 = curl(cx + side * 7.0, 113, math.radians(90 - side * 60) + math.pi, 9, 0.1, 0.9, side)
                for pts, w0, w1, knob in ((stem, 0.95, 0.6, 0.0), (bud, 0.75, 0.45, 0.9), (bud2, 0.65, 0.4, 0.75)):
                    if not top:
                        pts = mirror_y(pts, 128)
                    g.bar(shift(pts, 0, oy), w0, w1, 0.5, knob=knob)
        g.dome(cx, 128 + oy, 1.9, 0.6)
        g.facets([(cx - 2.2, 128 + oy - 4.5), (cx, 128 + oy - 7.0), (cx + 2.2, 128 + oy - 4.5), (cx, 128 + oy - 3.0)],
                 bevel=0.4, top=0.5, z=0.5, ridge=0.4)
        g.facets([(cx - 2.2, 128 + oy + 4.5), (cx, 128 + oy + 3.0), (cx + 2.2, 128 + oy + 4.5), (cx, 128 + oy + 7.0)],
                 bevel=0.4, top=0.5, z=0.5, ridge=0.4)
        ring_collet(g, cx, 64 + oy, 4.3, 6.6, z=0.8)
        for a in range(4):
            ang = math.radians(45 + 90 * a)
            g.dome(cx + 7.2 * math.cos(ang), 64 + oy + 7.2 * math.sin(ang), 1.1, 0.7)


def frame_art(right):
    w, h = 32, 256
    img = Image(w, h)
    mapping = (lambda x, y: (w - x, y)) if right else None
    tone = marble_tone(9301, 8, 64)
    st = Metal()
    st.shape(lambda x, y: sd_box(x, y, 16.25, 128, 12.25, 200, 0.0), (4.0, -80, 28.5, 336), bevel=1.8, top=1.2)
    st.build(w, h)
    st.draw(img, MARBLE, shade=0.5, offset=(1.0, 1.4), blur=1.0, spec=0.25, gloss=20, mapping=mapping, gain=1.0,
            tone=(lambda x, y: tone(w - x, y)) if right else tone)
    g = Metal()
    g.bar([(5.0, -40), (5.0, 296)], 1.7, 1.7, 0.6)
    g.bar([(27.6, -40), (27.6, 296)], 0.85, 0.85, 0.4)
    frame_filigree(g)
    g.build(w, h)
    g.draw(img, GOLD, shade=0.45, offset=(0.8, 1.2), blur=0.7, spec=0.55, gloss=24, mapping=mapping)
    gx = w - 16.5 if right else 16.5
    for k in range(-1, 3):
        draw_gem(img, gx, 64 + 128 * k, 4.6, RUBY, seed=1)
    return img


def frame():
    frame_art(False).save("frame.png")
    return frame_art(True).save("frame_outer.png")


# --- Arch and base --------------------------------------------------------------------------------------------------
# The arch, 128 x 32, tiled across (along the top): a white marble band (y 3 to 19) between a gold rail above and a gold
# fillet below, gold filigree scrolls flowing along it from a sunburst medallion every 64, a row of marble scallops hung
# under it with a gold bead at each cusp; clear below the scallops.

def arch():
    w, h = 128, 32
    img = Image(w, h)
    sc = [(8.0 + 16 * k, 19.0) for k in range(-1, 9)]

    def marble_sdf(x, y):
        d = sd_box(x, y, 64, 11.0, 90, 8.0, 0.0)
        for cx, cy in sc:
            d = min(d, max(math.hypot(x - cx, y - cy) - 6.6, cy - 1 - y))
        return d

    st = Metal()
    st.shape(marble_sdf, (-30, 2, 158, 26), bevel=1.6, top=1.1)
    st.build(w, h)
    st.draw(img, MARBLE, shade=0.5, offset=(0.8, 1.3), blur=0.9, spec=0.25, gloss=20, gain=1.0,
            tone=marble_tone(9401, 32, 8))
    g = Metal()
    g.bar([(-20, 2.6), (148, 2.6)], 1.5, 1.5, 0.5)
    g.bar([(-20, 19.2), (148, 19.2)], 0.8, 0.8, 0.4)
    for c in (32.0, 96.0):
        ring_collet(g, c, 11.0, 3.2, 4.6, z=0.8, bevel=0.7, top=0.8)
        g.dome(c, 11.0, 2.6, 0.9)
        sunburst(g, c, 11.0, 4.4, 7.6, 6.2, n=16, z=0.6, hw=0.9)
        for side in (-1, 1):
            stem = bezier((c + side * 8.0, 11.0), (c + side * 14, 5.0), (c + side * 22, 17.0), (c + side * 31.0, 11.0), 20)
            up = curl(c + side * 15.5, 8.2, math.radians(-90 + side * 60), 11, 0.1, 0.8, -side)
            dn = curl(c + side * 24.5, 13.5, math.radians(90 - side * 60), 10, 0.1, 0.85, -side)
            g.bar(stem, 0.85, 0.6, 0.5)
            g.bar(up, 0.7, 0.45, 0.5, knob=0.85)
            g.bar(dn, 0.65, 0.4, 0.5, knob=0.8)
        g.dome(c + 32.0, 11.0, 1.4, 0.6)
    for k in range(-1, 9):
        g.dome(16.0 * k, 21.6, 1.2, 0.5)
    g.tile(128)
    g.build(w, h)
    g.draw(img, GOLD, shade=0.45, offset=(0.7, 1.1), blur=0.7, spec=0.55, gloss=24)
    return img.save("arch.png")


# The base, 128 x 16, tiled across (along the bottom): a thin white marble band with gold rails at its edges and a running
# gold scroll (a wave curling over every 16) between them.

def base():
    w, h = 128, 16
    img = Image(w, h)
    st = Metal()
    st.shape(lambda x, y: sd_box(x, y, 64, 7.6, 90, 4.9, 0.0), (-30, 2, 158, 13), bevel=1.3, top=1.0)
    st.build(w, h)
    st.draw(img, MARBLE, shade=0.45, offset=(0.6, 1.0), blur=0.7, spec=0.25, gloss=20, gain=1.0,
            tone=marble_tone(9451, 32, 4))
    g = Metal()
    g.bar([(-20, 3.0), (148, 3.0)], 0.9, 0.9, 0.5)
    g.bar([(-20, 12.2), (148, 12.2)], 0.85, 0.85, 0.5)
    for k in range(-1, 9):
        x0 = 16.0 * k
        g.bar(bezier((x0, 10.4), (x0 + 5, 10.6), (x0 + 6.5, 5.6), (x0 + 11.0, 5.8), 10), 0.6, 0.55, 0.4)
        g.bar(curl(x0 + 11.0, 5.8, 0.0, 6.5, 0.4, 1.4, 1), 0.55, 0.4, 0.4, knob=0.7)
        g.bar(bezier((x0 + 11.0, 5.8), (x0 + 13.5, 5.8), (x0 + 14.5, 10.4), (x0 + 16.0, 10.4), 8), 0.55, 0.6, 0.4)
    g.tile(128)
    g.build(w, h)
    g.draw(img, GOLD, shade=0.45, offset=(0.5, 0.8), blur=0.5, spec=0.55, gloss=24)
    return img.save("base.png")


# --- Emblem ---------------------------------------------------------------------------------------------------------
# The crest, 128 x 128: a crimson roundel in a white marble rim (a gold fillet inside it, gold beads round it), a gold
# sunburst of 24 rays on the crimson, and over it a gold phoenix rising: its head turned to the left with a short beak and
# a crest of three plumes, its wings spread up and out in four curving flame feathers a side, three tail plumes curling
# below. Lit from the top left.

def _emb(pts):
    return [(66 + (x - 66) * 0.9, 56 + (y - 56) * 0.9) for x, y in pts]


EMB_WING = _emb(bezier((66, 52), (70, 38), (84, 24), (101, 15), 12) + [
    (96, 24), (105, 23), (96, 33), (104, 35), (93, 43), (100, 47), (88, 52), (91, 58), (79, 59), (70, 62), (66, 57)])
EMB_LINES = [_emb(ln) for ln in (bezier((69, 53), (74, 44), (82, 34), (96, 24), 10), [(72, 54), (96, 33)],
                                 [(72, 55), (93, 43)], [(71, 56), (88, 52)], [(70, 57), (79, 59)])]


def phoenix_emblem(g, c=64.0):
    """The emblem's phoenix as forged gold; returns the engraved lines between its feathers."""
    # Wings: each a scalloped blade of five feathers, spread up and out.
    L = Lines(margin=4)
    for side in (1, -1):
        pts = EMB_WING if side > 0 else mirror_x(EMB_WING, c)[::-1]
        sdf, box = poly(pts)
        g.shape(sdf, box, bevel=1.6, top=1.2, z=0.6, ridge=0.08)
        for ln in EMB_LINES:
            L.add(ln if side > 0 else mirror_x(ln, c))
    # Body and head.
    g.bar(bezier((c, 46), (c + 1.0, 56), (c + 0.8, 66), (c, 78), 16), 3.9, 1.8, 2.2)
    g.dome(c - 0.5, 41.5, 5.0, 2.4)
    g.facets([(c - 4.4, 39.6), (c - 12.0, 42.8), (c - 4.0, 44.4)], bevel=0.5, top=0.6, z=3.2, ridge=0.5)
    for j in range(3):
        g.bar(curl(c + 1.5, 38.0, math.radians(-70 + j * 25), 9 + j * 2, 0.05, 0.5, 1), 1.3, 0.5, 2.6, knob=0.9)
    # Tail: three plumes curling below.
    g.bar(curl(c, 76, math.radians(90), 20, 0.0, 0.5, 1), 2.2, 0.5, 1.6, knob=1.0)
    for side in (-1, 1):
        g.bar(curl(c + side * 1.5, 75, math.radians(90 + side * 32), 21, 0.02, 0.55, -side), 1.9, 0.45, 1.5, knob=1.0)
    L.build(128, 128)
    return L


def crest():
    s, c = 128, 64.0
    img = Image(s, s)
    rim = Metal()
    rim.shape(lambda x, y: max(math.hypot(x - c, y - c) - 57.0, 46.5 - math.hypot(x - c, y - c)), (6, 6, 122, 122),
              bevel=2.2, top=1.4, ridge=0.1)
    rim.build(s, s)
    rim.draw(img, MARBLE, shade=0.55, offset=(1.2, 1.8), blur=1.2, spec=0.3, gloss=20, gain=1.0,
             tone=marble_tone(9601, 32, 32))
    disc = Metal()
    disc.shape(lambda x, y: math.hypot(x - c, y - c) - 46.8, (17, 17, 111, 111), bevel=2.5, top=0.6)
    disc.build(s, s)
    disc.draw(img, CRIMSON, shade=0, spec=0.15, gloss=20,
              tone=lambda x, y: 0.12 - 0.003 * ((x - c) + (y - c)) - 0.004 * math.hypot(x - c, y - c))
    # The rim's inner lip shades the crimson a little at its top left.
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - c, y + 0.5 - c)
            if d < 47:
                lip = math.hypot(x + 0.5 - c + 1.4, y + 0.5 - c + 1.8)
                img.darken(y * s + x, 0.55 * smoothstep(43.5, 47.0, lip))
    rays = Metal()
    sunburst(rays, c, c, 15.0, 44.0, 34.0, n=24, z=0.2, hw=1.6)
    rays.build(s, s)
    rays.draw(img, GOLD, shade=0.45, offset=(0.8, 1.2), blur=0.8, spec=0.4, gloss=22, tone=lambda x, y: -0.24)
    g = Metal()
    g.bar(circle_pts(c, c, 46.0, 200), 0.9, 0.9, 1.6)
    for k in range(24):
        a = math.radians(7.5 + 15 * k)
        g.dome(c + 51.8 * math.cos(a), c + 51.8 * math.sin(a), 1.4, 1.2)
    g.build(s, s)
    g.draw(img, GOLD, shade=0.4, offset=(0.7, 1.0), blur=0.6, spec=0.55, gloss=24)
    ph = Metal()
    lines = phoenix_emblem(ph, c)
    ph.build(s, s)
    ph.draw(img, GOLD_HI, shade=0.65, offset=(1.3, 1.9), blur=1.3, spec=0.6, gloss=24)
    for y in range(10, 80):
        for x in range(20, 108):
            i = y * s + x
            if img.a[i] > 0.5 and ph.field(x + 0.5, y + 0.5)[0] < -0.6:
                d = lines.dist(x + 0.5, y + 0.5)
                img.darken(i, 0.45 * cover(d - 0.4, 0.6))
                lip = cover(lines.dist(x - 0.3, y - 0.3) - 0.4, 0.6)
                img.lighten(i, (1.0, 0.97, 0.8), 0.35 * lip * (1 - cover(d - 0.4, 0.6)))
    # The eye.
    for y in range(36, 46):
        for x in range(56, 68):
            img.darken(y * s + x, 0.75 * cover(math.hypot(x + 0.5 - (c - 1.6), y + 0.5 - 40.6) - 0.8, 0.7))
    return img.save("crest.png")


def glow():
    s = 128
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 64, y + 0.5 - 64)
            img.a[y * s + x] = math.exp(-(d / 26.0) ** 2) * (1 - smoothstep(52.0, 62.0, d))
    return img.save("glow.png")


# --- Mana crystals --------------------------------------------------------------------------------------------------
# A mana crystal: a long hexagonal prism coming to a point at each end (a ridge down its middle, facets either side),
# mana blue, a little light inside, set in a gold cap. ring.png: six small ones round a circle of radius 48, each pointing
# out from the middle, its gold cap toward the middle, a faint blue light round each. crystal.png: one tall upright, its
# gold cap and finial at the top and a gold point below.

def crystal_pts(cx, cy, ang, L, hw, back=0.12, front=0.28):
    """A crystal's outline: from its base (cx, cy) along ang for L, half width hw."""
    ux, uy, px, py = math.cos(ang), math.sin(ang), -math.sin(ang), math.cos(ang)

    def P(a, b):
        return (cx + ux * a + px * b, cy + uy * a + py * b)

    return [P(0, 0), P(L * back, hw), P(L * (1 - front), hw), P(L, 0), P(L * (1 - front), -hw), P(L * back, -hw)]


def mana_crystal(img, cx, cy, ang, L, hw, cap, finial=0.0, point=0.0, glow_a=0.0):
    pts = crystal_pts(cx, cy, ang, L, hw)
    if glow_a:
        mx, my = cx + math.cos(ang) * L * 0.5, cy + math.sin(ang) * L * 0.5
        glow_at(img, mx, my, L * 0.42, glow_a, MANA, cut=L * 0.95)
    m = Metal()
    m.facets(pts, bevel=0.5, top=0.4, ridge=0.55)
    m.build(img.w, img.h)
    m.draw(img, gem(MANA), shade=0.5, offset=(0.9, 1.3), blur=0.9, spec=0.75, gloss=30, gain=1.3)
    sdf, _ = convex_sdf(pts)
    # Light inside: brighter toward the middle line, as a lit crystal.
    ux, uy = math.cos(ang), math.sin(ang)
    for y in range(img.h):
        for x in range(img.w):
            i = y * img.w + x
            if img.a[i] <= 0.5:
                continue
            d = sdf(x + 0.5, y + 0.5)
            if d > 0:
                continue
            along = ((x + 0.5 - cx) * ux + (y + 0.5 - cy) * uy) / L
            img.lighten(i, (0.85, 0.95, 1.0), 0.28 * smoothstep(0.5, 3.5, -d) * math.sin(math.pi * clamp(along)) ** 2)
    g = Metal()
    px, py = -math.sin(ang), math.cos(ang)
    a0, a1 = L * 0.02, L * cap
    capw = hw + 1.2
    g.facets([(cx + ux * a0 + px * capw * 0.65, cy + uy * a0 + py * capw * 0.65),
              (cx + ux * a1 + px * capw, cy + uy * a1 + py * capw), (cx + ux * (a1 + 1.4), cy + uy * (a1 + 1.4)),
              (cx + ux * a1 - px * capw, cy + uy * a1 - py * capw),
              (cx + ux * a0 - px * capw * 0.65, cy + uy * a0 - py * capw * 0.65)], bevel=0.6, top=0.7, z=1.0,
             ridge=0.35)
    if finial:
        g.facets([(cx + ux * a0 + px * 1.6, cy + uy * a0 + py * 1.6), (cx - ux * finial, cy - uy * finial),
                  (cx + ux * a0 - px * 1.6, cy + uy * a0 - py * 1.6)], bevel=0.4, top=0.5, z=1.2, ridge=0.5)
        g.dome(cx - ux * finial * 0.45, cy - uy * finial * 0.45, 1.6, 1.3)
    if point:
        e = L
        g.facets([(cx + ux * (e - L * 0.06) + px * 2.6, cy + uy * (e - L * 0.06) + py * 2.6),
                  (cx + ux * (e + point), cy + uy * (e + point)),
                  (cx + ux * (e - L * 0.06) - px * 2.6, cy + uy * (e - L * 0.06) - py * 2.6)], bevel=0.4, top=0.5,
                 z=1.0, ridge=0.5)
    g.build(img.w, img.h)
    g.draw(img, GOLD, shade=0.45, offset=(0.7, 1.0), blur=0.7, spec=0.6, gloss=24)


def ring():
    s = 128
    img = Image(s, s)
    for k in range(6):
        a = math.radians(-90 + 60 * k)
        mana_crystal(img, 64 + 38 * math.cos(a), 64 + 38 * math.sin(a), a, 21.0, 4.4, 0.24, glow_a=0.22)
    return img.save("ring.png")


def crystal():
    w, h = 64, 128
    img = Image(w, h)
    glow_at(img, 32, 64, 22, 0.25, MANA, cut=30)
    mana_crystal(img, 32.0, 22.0, math.pi / 2, 84.0, 11.0, 0.14, finial=12.0, point=14.0)
    return img.save("crystal.png")


# --- Broom ----------------------------------------------------------------------------------------------------------
# The arcane broom, 64 x 128, upright: a slender white handle banded in gold, a gold finial curling at its top, a flared
# head of pale gold straw (many fine straws fanning from a gold binding), and a faint ring of arcane light round its
# middle (its back half behind the handle, its front half over it).

STRAW = [(0.0, (0.14, 0.09, 0.03)), (0.3, (0.45, 0.33, 0.14)), (0.55, (0.86, 0.72, 0.42)), (0.8, (0.97, 0.88, 0.62)),
         (1.0, (1.0, 0.97, 0.84))]


def broom_ring(img, front):
    cx, cy, rx, ry = 32.0, 56.0, 15.0, 4.2
    for y in range(int(cy - 12), int(cy + 12)):
        for x in range(4, 60):
            X, Y = x + 0.5, y + 0.5
            # Distance to the ellipse, roughly, and which half it is on.
            u, v = (X - cx) / rx, (Y - cy) / ry
            r = math.hypot(u, v)
            d = abs(r - 1) * min(rx, ry) * 1.6
            if (Y >= cy) != front:
                continue
            a = 0.75 * cover(d - 0.35, 0.6) + 0.35 * math.exp(-(d / 2.2) ** 2)
            if a > 0.004:
                img.over(y * img.w + x, mix(MANA, (1, 1, 1), 0.5 * cover(d - 0.35, 0.6)), clamp(a) * 0.8)


def broom():
    w, h = 64, 128
    img = Image(w, h)
    broom_ring(img, False)
    straw = Metal()
    rng = random.Random(9801)
    for k in range(17):
        u = k / 16.0 - 0.5
        bx = 32 + u * 9
        ex = 32 + u * 30 + rng.uniform(-0.8, 0.8)
        ey = 121.0 - abs(u) * 6 + rng.uniform(-1.2, 1.2)
        straw.bar(bezier((bx, 88), (bx + u * 4, 98), (ex - u * 4, 110), (ex, ey), 10), 1.25, 0.55, 0.2 + 0.2 * (
            1 - abs(u)))
    straw.build(w, h)
    straw.draw(img, STRAW, shade=0.5, offset=(1.0, 1.4), blur=0.9, spec=0.35, gloss=20)
    hd = Metal()
    hd.bar([(32, 18), (32, 90)], 2.0, 2.3, 0.6)
    hd.build(w, h)
    hd.draw(img, MARBLE, shade=0.5, offset=(1.0, 1.4), blur=0.9, spec=0.45, gloss=24, gain=1.1)
    g = Metal()
    for y0, hw in ((24, 2.9), (40, 2.7), (72, 2.9)):
        g.bar([(32 - hw, y0), (32 + hw, y0)], 1.2, 1.2, 1.2)
    g.shape(lambda x, y: sd_box(x, y, 32, 89.5, 4.6, 4.2, 1.2), (27, 85, 37, 94), bevel=1.0, top=1.2, z=1.0, ridge=0.1)
    g.bar([(26.8, 92.5), (37.2, 92.5)], 0.9, 0.9, 2.0)
    g.bar([(32, 19), (32, 14)], 1.4, 1.1, 0.8)
    g.bar(curl(32, 14, math.radians(-90), 22, 0.05, 0.75, -1), 1.3, 0.5, 0.8, knob=1.3)
    g.bar(curl(32, 14, math.radians(-90), 12, 0.15, 0.95, 1), 0.9, 0.45, 0.8, knob=1.0)
    g.build(w, h)
    g.draw(img, GOLD, shade=0.5, offset=(0.8, 1.2), blur=0.7, spec=0.6, gloss=24)
    broom_ring(img, True)
    return img.save("broom.png")


# --- Sphere ---------------------------------------------------------------------------------------------------------
# A verdant sphere, 128 x 128: a glowing orb (a white-gold heart, fel green toward its rim, slow swirls inside, a hot
# highlight at its top left) and two thin gold rings round it, one nearly level and one tilted, each passing behind the
# orb and in front. sphere_glow.png: white, the orb's light alone on the same canvas, for an ADD pulse.

SPH_C, SPH_R = (64.0, 64.0), 24.0
SPH_RINGS = [(41.0, 10.0, -14.0, 1.0), (36.0, 12.5, 52.0, 0.85)]


def sphere_ring(m, rx, ry, tilt, w, front):
    cx, cy = SPH_C
    ct, st_ = math.cos(math.radians(tilt)), math.sin(math.radians(tilt))
    pts = []
    run = []
    for k in range(241):
        a = TAU * k / 240
        ex, ey = rx * math.cos(a), ry * math.sin(a)
        p = (cx + ex * ct - ey * st_, cy + ex * st_ + ey * ct)
        if (math.sin(a) >= 0) == front:
            run.append(p)
        elif run:
            pts.append(run)
            run = []
    if run:
        pts.append(run)
    for r in pts:
        if len(r) > 1:
            m.bar(r, w, w, 0.6)


def sphere():
    s = 128
    img = Image(s, s)
    cx, cy = SPH_C
    back = Metal()
    for rx, ry, tilt, w in SPH_RINGS:
        sphere_ring(back, rx, ry, tilt, w, False)
    back.build(s, s)
    back.draw(img, GOLD, shade=0.4, offset=(0.8, 1.1), blur=0.7, spec=0.55, gloss=24, tone=lambda x, y: -0.1)
    glow_at(img, cx, cy, SPH_R * 1.05, 0.5, (0.55, 0.95, 0.35), cut=SPH_R * 2.1)
    sw = Noise(9851, 8, 8)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            d = math.hypot(X - cx, Y - cy)
            if d > SPH_R + 1.5:
                continue
            if d < SPH_R - 1.5:
                cov = 1.0
            else:
                cov = sum(1 for j in range(4) for i in range(4)
                          if math.hypot(X + (i + 0.5) / 4 - 0.5 - cx, Y + (j + 0.5) / 4 - 0.5 - cy) < SPH_R) / 16
            r = min(1.0, d / SPH_R)
            nz = math.sqrt(max(0.0, 1 - r * r))
            n = ((X - cx) / SPH_R, (Y - cy) / SPH_R, nz)
            swirl = sw.fbm((X - cx) / 9 + 4 + 0.8 * math.sin(r * 4), (Y - cy) / 9 + 4, 3)
            heat = clamp(0.92 - 0.75 * r ** 1.6 + 0.16 * swirl + 0.12 * (dot_l(n) - LIGHT[2]))
            col = ramp([(0.0, (0.06, 0.28, 0.05)), (0.35, (0.22, 0.62, 0.14)), (0.6, FEL), (0.8, (0.82, 0.98, 0.5)),
                        (1.0, (1.0, 0.98, 0.78))], heat)
            sp = 0.75 * dot_h(n) ** 40 + 0.25 * math.exp(-(math.hypot(X - cx + 9, Y - cy + 10) / 4.5) ** 2)
            col = tuple(clamp(cc + sp) for cc in col)
            img.over(y * s + x, col, cov)
    front = Metal()
    for rx, ry, tilt, w in SPH_RINGS:
        sphere_ring(front, rx, ry, tilt, w, True)
    front.build(s, s)
    front.draw(img, GOLD, shade=0.45, offset=(0.8, 1.1), blur=0.8, spec=0.6, gloss=24)
    return img.save("sphere.png")


def sphere_glow():
    s = 128
    img = white(s, s)
    cx, cy = SPH_C
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
            a = 0.85 * math.exp(-(d / (SPH_R * 0.95)) ** 2) + 0.35 * math.exp(-(d / (SPH_R * 1.8)) ** 2)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(50.0, 61.0, d))
    return img.save("sphere_glow.png")


# --- Motes, glints, sparks, embers ----------------------------------------------------------------------------------

def mote():
    s = 32
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 16, y + 0.5 - 16)
            a = math.exp(-(d / 2.6) ** 2) + 0.4 * math.exp(-(d / 6.5) ** 2)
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
    return star(64, 20.0, 2.8, (0.3, 9.0), rays=0.9, diag=0.2, cut=30.5).save("spark.png")


def ember():
    s = 32
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 16, y + 0.5 - 16)
            a = cover(d - 1.6, 0.9) + 0.55 * math.exp(-(d / 3.4) ** 2) + 0.22 * math.exp(-(d / 7.5) ** 2)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(12.5, 15.0, d))
    return img.save("ember.png")


# --- Corners --------------------------------------------------------------------------------------------------------
# A small bag's corners, 64 x 64: a solid block of white marble 44 across (10 to 54) that caps the joint where the arch,
# the pilasters and the base end (they run under it): bevelled edges, a thin gold rim inset along them with a gold bead
# at each of its corners, and in its middle a gold sunburst rosette round a ruby. Opaque inside the square, clear
# outside it. Drawn for each corner (its veins read where it lands), lit from the top left.

CORNER_LO, CORNER_HI = 10.0, 54.0


def corners():
    s, c, hw = 64, 32.0, (CORNER_HI - CORNER_LO) / 2
    st = Metal()
    st.shape(lambda x, y: sd_box(x, y, c, c, hw, hw, 1.0), (CORNER_LO, CORNER_LO, CORNER_HI, CORNER_HI), bevel=2.4,
             top=1.4, ridge=0.04)
    st.build(s, s)
    g = Metal()
    r = hw - 3.4
    g.shape(lambda x, y: abs(sd_box(x, y, c, c, r, r, 0.8)) - 0.75, (c - r - 2, c - r - 2, c + r + 2, c + r + 2),
            bevel=0.6, top=0.7, z=0.4, ridge=0.1)
    for sx in (-1, 1):
        for sy in (-1, 1):
            g.dome(c + sx * r, c + sy * r, 1.5, 0.6)
    ring_collet(g, c, c, 4.2, 6.4, z=0.8, bevel=0.8, top=0.9)
    sunburst(g, c, c, 6.6, 15.0, 11.0, n=16, z=0.5, hw=1.3)
    for k in range(8):
        a = math.radians(22.5 + 45 * k)
        g.dome(c + 16.2 * math.cos(a), c + 16.2 * math.sin(a), 1.0, 0.5)
    g.build(s, s)
    tone = marble_tone(9701, 16, 16, amp=0.8)
    for name, fx, fy in (("corner_tl.png", False, False), ("corner_tr.png", True, False),
                         ("corner_bl.png", False, True), ("corner_br.png", True, True)):
        img = Image(s, s)

        def mapping(x, y, fx=fx, fy=fy):
            return (s - x if fx else x), (s - y if fy else y)

        st.draw(img, MARBLE, shade=0.55, offset=(1.2, 1.6), blur=1.0, spec=0.3, gloss=20, gain=1.0, mapping=mapping,
                tone=lambda x, y, m=mapping: tone(*m(x, y)))
        g.draw(img, GOLD, shade=0.5, offset=(0.8, 1.2), blur=0.7, spec=0.6, gloss=24, mapping=mapping)
        draw_gem(img, c, c, 4.4, RUBY, seed=3, gain=1.6)
        img.save(name)


# --- Gold leaf field ------------------------------------------------------------------------------------------------
# goldleaf.png, 128 x 128, opaque, tiled both ways: hammered gold leaf laid as overlapping squares (a jittered 4 x 4 grid,
# each a little turned and larger than its cell, later ones on top, every one repeated a tile either way), each its own
# warm tone, a fine net of crinkles over all (ridged noise), the leaves' edges stepping up (a thin dark seam under each
# edge, its lip catching the light), shaded from the top left with hot glints on the crinkles.

def goldleaf():
    s = 128
    rng = random.Random(9601)
    leaves = []
    for j in range(4):
        for i in range(4):
            cx, cy = (i + 0.5) * 32 + rng.uniform(-7, 7), (j + 0.5) * 32 + rng.uniform(-7, 7)
            a = math.radians(rng.uniform(-14, 14))
            leaves.append((cx, cy, math.cos(a), math.sin(a), rng.uniform(19, 23), rng.uniform(-0.07, 0.07)))
    rng.shuffle(leaves)
    crk, crk2, tn = Noise(9602, 32, 32), Noise(9603, 64, 64), Noise(9604, 8, 8)

    def leaf_at(x, y):
        """(index, distance inside its edge) of the topmost leaf over (x, y)."""
        for k in range(len(leaves) - 1, -1, -1):
            cx, cy, ca, sa, h, _ = leaves[k]
            dx, dy = wrap_d(x - cx, s), wrap_d(y - cy, s)
            u, v = dx * ca + dy * sa, -dx * sa + dy * ca
            d = h - max(abs(u), abs(v))
            if d > 0:
                return k, d
        return -1, 99.0

    H = [0.0] * (s * s)
    info = [None] * (s * s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            k, d = leaf_at(X, Y)
            r = 1 - abs(crk.fbm(X / 4, Y / 4, 3))
            r2 = 1 - abs(crk2.fbm(X / 2, Y / 2, 2))
            H[y * s + x] = (0.9 * r ** 12 + 0.2 * r2 ** 8 + 2.2 * tn.fbm(X / 16, Y / 16, 2)
                            + 2.0 * smoothstep(0.0, 1.5, d) * (k + 1) / 16)
            info[y * s + x] = (k, d)
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    for y in range(s):
        for x in range(s):
            i = y * s + x
            gx = (H[y * s + (x + 1) % s] - H[y * s + (x - 1) % s]) * 0.5
            gy = (H[((y + 1) % s) * s + x] - H[((y - 1) % s) * s + x]) * 0.5
            n = norm3(-gx * 1.3, -gy * 1.3, 1.0)
            k, d = info[i]
            t = 0.62 + (dot_l(n) - LIGHT[2]) * 1.2 + leaves[k][5]
            col = ramp(GOLD, t)
            seam = 0.6 * cover(d - 0.7, 0.6)
            sp = 0.7 * dot_h(n) ** 30
            img.r[i], img.g[i], img.b[i] = (clamp(col[0] * (1 - seam) + sp), clamp(col[1] * (1 - seam) + sp * 0.95),
                                            clamp(col[2] * (1 - seam) + sp * 0.75))
    return img.save("goldleaf.png")


# --- Controls -------------------------------------------------------------------------------------------------------

DARK_RED = [(0.0, (0.02, 0.003, 0.003)), (0.3, (0.07, 0.01, 0.01)), (0.55, (0.15, 0.02, 0.02)),
            (0.8, (0.3, 0.05, 0.04)), (1.0, (0.6, 0.2, 0.15))]


def plate(material, outer, w=128, h=32, bevel=2.2, tone=None, rim=None, rim_w=1.6, glow=0.0, glow_col=SUN,
          dark_bevel=0.35, spec=0.4, halo=2.4):
    """A plate: outer(x, y) its signed distance, bevelled to a face lit from the top left; tone(x, y) on its ramp; rim: a
    metal band rim_w wide inside its edge; glow: a line of light just inside the rim, a hot core in a soft halo."""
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
            if glow:
                e = abs(d - rim_w - 1.6)
                img.lighten(i, glow_col, glow * (0.3 * math.exp(-(e / halo) ** 2) + 0.06))
                img.lighten(i, mix(glow_col, (1, 1, 1), 0.55), glow * 0.85 * cover(e - 0.35, 0.6))
    if rim:
        b = Metal()
        b.shape(lambda x, y: max(outer(x, y), -(outer(x, y) + rim_w)), (0, 0, w, h), bevel=0.8, top=0.8, z=0.3)
        b.build(w, h)
        b.draw(img, rim, shade=0.35, offset=(0.5, 0.8), blur=0.6, spec=0.5, gloss=22)
    return img


# The tab's left end a pointed leaf (an ogee curve to a point at the middle), its right end square.
TAB_LEAF = [(1.0 + 17 * (0.45 * t + 0.55 * t ** 2.2), 16 - 15 * t) for t in [k / 8 for k in range(9)]]
TAB_OUTER = convex_sdf(TAB_LEAF + [(127.5, 1.0), (127.5, 31.0)] + [(x, 32 - y) for x, y in TAB_LEAF[::-1]][:-1])[0]


def tabs():
    lac = Noise(9751, 32, 8)

    def tone(x, y, lift=0.0):
        return lift + 0.03 * lac.fbm(x / 4, y / 4, 2) - 0.08 * (y - 16) / 16

    plate(CRIMSON, TAB_OUTER, tone=tone, rim=GOLD, rim_w=1.2).save("tab.png")
    plate(CRIMSON, TAB_OUTER, tone=lambda x, y: tone(x, y, 0.06), rim=GOLD_HI, rim_w=1.6, glow=0.75).save(
        "tab_selected.png")


BUTTON_OUTER = convex_sdf([(0.5, 8.0), (8.0, 0.5), (120.0, 0.5), (127.5, 8.0), (127.5, 24.0), (120.0, 31.5),
                           (8.0, 31.5), (0.5, 24.0)])[0]


def buttons():
    def rows(y):
        # Two facets meeting a little above the middle: the upper one catching the light. Same in every column.
        return -0.1 * (y - 16) / 16 + 0.05 * smoothstep(13.0, 12.0, y)

    for name, material, lift, rim_w, line in (("button.png", CRIMSON, 0.02, 2.4, 0.55),
                                              ("button_plain.png", CRIMSON, -0.04, 1.4, 0.0),
                                              ("button_danger.png", DARK_RED, 0.0, 1.4, 0.0)):
        img = plate(material, BUTTON_OUTER, tone=lambda x, y, lift=lift: rows(y) + lift, rim=GOLD, rim_w=rim_w,
                    dark_bevel=0.4, glow=line, glow_col=GOLD_C, halo=1.4)
        g = Metal()
        for cx in (6.2, 121.8):
            g.facets([(cx - 2.6, 16), (cx, 11.8), (cx + 2.6, 16), (cx, 20.2)], bevel=0.5, top=0.6, z=1.0, ridge=0.5)
        g.build(128, 32)
        g.draw(img, GOLD, shade=0.4, offset=(0.4, 0.6), blur=0.5, spec=0.7, gloss=26)
        img.save(name)


# --- Engine light ---------------------------------------------------------------------------------------------------

def trail():
    w, h = 128, 32
    img = white(w, h)
    n1, n2 = Noise(9901, 16, 8), Noise(9902, 32, 8)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            u = X / w
            cy = 16 + 3.0 * u * n1.fbm(X / 12, 1.5, 2)
            sig = 6.5 * (1 - 0.55 * u)
            v = math.exp(-((Y - cy) / sig) ** 2)
            wisp = 0.55 + 0.45 * n2.fbm(X / 6 - Y / 10, Y / 3, 3)
            core = math.exp(-((Y - cy) / (sig * 0.35)) ** 2)
            a = (1 - u) ** 1.4 * (v * lerp(1.0, wisp, smoothstep(0.0, 0.5, u) * 0.8 + 0.2) + 0.5 * core * (1 - u))
            a *= 1 - smoothstep(0.86, 1.0, u)
            a *= smoothstep(0, 4.0, min(Y, h - Y))
            img.a[y * w + x] = clamp(a)
    return img.save("trail.png")


def line():
    w, h = 64, 16
    img = white(w, h)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            d = abs(Y - 8.0)
            a = cover(d - 1.0, 0.6) + 0.45 * math.exp(-(d / 2.4) ** 2)
            for c in (16.0, 48.0):
                dd = abs(X - c) + abs(Y - 8.0)
                a += cover(dd - 2.6, 0.7) + 0.35 * math.exp(-(math.hypot(X - c, Y - 8) / 3.0) ** 2)
            img.a[y * w + x] = clamp(a)
    return img.save("line.png")


def flame():
    s = 128
    img = white(s, s)
    n1, n2 = Noise(9961, 16, 4), Noise(9962, 16, 16)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            hgt = 1 - Y / s
            warp = n2.fbm(X / 8, Y / 8, 2)
            # Noise stretched up the band: tongues of flame, their edges where it crosses the falling level.
            tongue = n1.fbm(X / 8 + 0.7 * warp, Y / 32, 3)
            v = 1.25 * (1 - hgt) ** 1.3 + 0.5 * tongue - 0.42
            a = smoothstep(0.0, 0.4, v) * (0.85 + 0.15 * n2.fbm(X / 4, Y / 6 + 3, 2))
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(0.82, 1.0, hgt))
    return img.save("flame.png")


def edge():
    w, h = 64, 16
    img = white(w, h)
    n1, n2 = Noise(9971, 16, 4), Noise(9972, 32, 8)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            depth = 5.5 + 3.0 * n1.fbm(X / 4, 0.5, 2)
            a = clamp(1 - Y / depth) ** 1.4 * (0.8 + 0.2 * n2.fbm(X / 2, Y / 2, 2))
            a += 0.25 * math.exp(-(Y / (depth * 1.4)) ** 2)
            img.a[y * w + x] = clamp(a) * (1 - smoothstep(10.0, 15.5, Y))
    return img.save("edge.png")


def radiance():
    s = 256
    img = white(s, s)
    rn = Noise(9981, 96, 1)
    rn2 = Noise(9982, 48, 1)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5 - 128, y + 0.5 - 128
            d = math.hypot(X, Y)
            a = math.atan2(Y, X)
            r1 = max(0.0, rn.at(a / TAU * 96, 0.5)) ** 2.2
            r2 = max(0.0, rn2.at(a / TAU * 48 + 5, 0.5)) ** 1.5
            rays = (0.75 * r1 + 0.5 * r2) * math.exp(-(d / 70.0)) * smoothstep(6.0, 22.0, d)
            disc = cover(d - 14.0, 3.0) * 0.95
            soft = 0.5 * math.exp(-(d / 36.0) ** 2) + 0.18 * math.exp(-(d / 80.0) ** 2)
            v = disc + soft + rays
            img.a[y * s + x] = clamp(v) * (1 - smoothstep(100.0, 126.0, d))
    return img.save("radiance.png")


# --- Gold leaf ------------------------------------------------------------------------------------------------------
# A fragment of gold leaf, 32 x 32: a torn irregular flake, crumpled into tilted facets (each a cell of a jittered grid,
# its own plane), shaded gold from the top left, its edges a little translucent.

def leaf():
    s = 32
    img = Image(s, s)
    rng = random.Random(9991)
    pts = []
    for k in range(19):
        a = TAU * k / 19 + rng.uniform(-0.1, 0.1)
        r = rng.uniform(10.0, 13.0) if k % 3 else rng.uniform(8.0, 10.0)
        pts.append((16 + r * math.cos(a), 16 + r * 0.8 * math.sin(a)))
    cells = Cells(9992, 32, 3, 0.9)
    tilts = [(rng.uniform(-0.2, 0.2), rng.uniform(-0.2, 0.2)) for _ in range(9)]

    def height(x, y):
        _, cid, (px, py) = cells.near(x, y)
        tx, ty = tilts[cid]
        return tx * (x - px) + ty * (y - py)

    def fn(x, y):
        d = sd_poly(x, y, pts)
        if d > 1.3:
            return 0.0, 0.0, 0.0
        cov = 1.0 if d < -1.3 else sum(1 for j in range(4) for i in range(4)
                                       if sd_poly(x + (i + 0.5) / 4 - 0.5, y + (j + 0.5) / 4 - 0.5, pts) < 0) / 16
        e, _, _ = cells.near(x, y)
        cov *= 0.72 + 0.28 * smoothstep(0.0, 3.0, -d)
        return cov, height(x, y), 0.15 * math.exp(-(e / 0.5) ** 2)

    relief(img, (0, 0, s, s), fn, GOLD, depth=1.0, gain=1.0, spec=0.6, gloss=18, cavity=0.5)
    return img.save("leaf.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "frame.png": (32, 256), "frame_outer.png": (32, 256), "arch.png": (128, 32),
         "base.png": (128, 16), "crest.png": (128, 128), "glow.png": (128, 128), "ring.png": (128, 128),
         "broom.png": (64, 128), "sphere.png": (128, 128), "sphere_glow.png": (128, 128), "crystal.png": (64, 128),
         "mote.png": (32, 32), "glint.png": (32, 32), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64),
         "corner_bl.png": (64, 64), "corner_br.png": (64, 64), "goldleaf.png": (128, 128), "tab.png": (128, 32), "tab_selected.png": (128, 32),
         "button.png": (128, 32), "button_plain.png": (128, 32), "button_danger.png": (128, 32),
         "phoenix.png": (512, 128), "trail.png": (128, 32), "line.png": (64, 16), "spark.png": (64, 64),
         "flame.png": (128, 128), "edge.png": (64, 16), "ember.png": (32, 32),
         "leaf.png": (32, 32), "radiance.png": (256, 256)}

WHITE = ["glow.png", "sphere_glow.png", "mote.png", "glint.png", "trail.png", "line.png", "spark.png",
         "flame.png", "edge.png", "ember.png", "radiance.png"]


def check_frames(name, frame, limit=10):
    """A strip of frames: nothing reaches across from one frame into the next (the columns either side of a join)."""
    w, h, px = read_rgba(name)
    worst = 0
    for k in range(1, w // frame):
        for x in (k * frame - 1, k * frame):
            worst = max(worst, max(px[y * w + x][3] for y in range(h)))
    ok = worst <= limit
    print("  frames %-14s joins alpha %d%s" % (name, worst, "" if ok else "  <-- FAILS"))
    return ok


def check_white(name):
    w, h, px = read_rgba(name)
    worst = max(255 - min(p[0], p[1], p[2]) for p in px)
    ok = worst == 0
    print("  white %-16s darkest channel %d below white%s" % (name, worst, "" if ok else "  <-- FAILS"))
    return ok


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("goldleaf.png", (True, False)), ("frame.png", (False,)), ("frame_outer.png", (False,)),
                       ("arch.png", (True,)), ("base.png", (True,)), ("line.png", (True,)),
                       ("flame.png", (True,)), ("edge.png", (True,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "glow.png", "ring.png", "broom.png", "sphere.png", "sphere_glow.png", "crystal.png",
                 "mote.png", "glint.png", "phoenix.png", "corner_tl.png", "corner_tr.png", "corner_bl.png",
                 "corner_br.png", "spark.png", "ember.png", "leaf.png", "radiance.png"):
        ok &= check_edges(name)
    for name, sides in (("arch.png", ("left", "right", "top")), ("base.png", ("left", "right")),
                        ("frame.png", ("top", "bottom")), ("frame_outer.png", ("top", "bottom")),
                        ("trail.png", ("left",)), ("line.png", ("left", "right")),
                        ("flame.png", ("left", "right", "bottom")), ("edge.png", ("left", "right", "top"))):
        ok &= check_edges(name, sides)
    ok &= check_frames("phoenix.png", 128)
    for name in ("corner_tl.png", "corner_tr.png", "corner_bl.png", "corner_br.png"):
        w, h, px = read_rgba(name)
        lo, hi = int(CORNER_LO) + 1, int(CORNER_HI) - 1
        least = min(px[y * w + x][3] for y in range(lo, hi) for x in range(lo, hi))
        good = least == 255
        print("  solid %-15s least alpha inside %d..%d: %d%s" % (name, lo, hi, least, "" if good else "  <-- FAILS"))
        ok &= good
    col, lum, cov = stats("goldleaf.png")
    good = cov > 0.999
    print("  goldleaf.png mean (%.3f, %.3f, %.3f), coverage %.3f%s" % (col[0], col[1], col[2], cov,
                                                                      "" if good else "  <-- FAILS"))
    ok &= good
    for name in ("button_plain.png", "button.png", "button_danger.png"):
        ok &= check_middle(name)
    for name in WHITE:
        ok &= check_white(name)
    col, lum, cov = stats("body.png")
    good = lum < 0.1 and cov > 0.99 and all(abs(col[c] - BODY_MEAN[c]) < 0.01 for c in range(3))
    print("  body.png  mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
        col[0], col[1], col[2], lum, cov, "" if good else "  <-- FAILS"))
    ok &= good
    for name in ("tab.png", "tab_selected.png", "button_plain.png", "button.png", "button_danger.png"):
        col, lum, cov = stats(name)
        good = lum < 0.32 and cov > 0.85
        print("  plate %-17s mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
            name, col[0], col[1], col[2], lum, cov, "" if good else "  <-- FAILS"))
        ok &= good
    # The trail is brightest at its left end and gone by its right.
    w, h, px = read_rgba("trail.png")
    left, right = max(px[y * w + 2][3] for y in range(h)), max(px[y * w + w - 1][3] for y in range(h))
    good = left > 200 and right == 0
    print("  trail.png left end alpha %d, right end %d%s" % (left, right, "" if good else "  <-- FAILS"))
    ok &= good
    return ok


PREVIEWS = ["crest.png", "ring.png", "broom.png", "sphere.png", "crystal.png", "corner_tl.png"]

MAKERS = [phoenix, body, frame, arch, base, crest, glow, ring, broom, sphere, sphere_glow, crystal, mote, glint,
          corners, goldleaf, tabs, buttons, trail, line, spark, flame, edge, ember, leaf, radiance]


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
