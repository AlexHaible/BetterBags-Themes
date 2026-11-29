#!/usr/bin/env python3
# Makes the Races - Undead theme's art (a BetterBags Next theme): the Forsaken's Undercity under Lordaeron, where
# "rivers of poisonous sludge flow through all avenues", the old "crypts and catacombs of Lordaeron's royalty" lie, the
# throne room's "floor is littered with dead rose petals", "mists constantly waft through the trees" of Tirisfal, and the
# Forsaken "are prescribed to stick to black, gray, and dark purple colors" (warcraft.wiki.gg). The stone colours, the
# gothic tracery, the plague's green glow and the emblem are this theme's own design in that spirit: no Forsaken crest, no
# game art copied, and no hanging cloth or banners. A body of weathered violet-grey ashlar (courses of blocks, damp moss
# stains, hairline cracks); a stone pilaster down the inner side with a channel of glowing slime between two bronze ribs
# and pointed-arch windows toward the feather, each side its own drawing; a cornice along the top, a blind arcade of
# pointed arches under a bronze rail with crocketed pinnacles, a few of them ruined; a cracked stone sill over a line of
# slime along the bottom; the emblem, a cracked skull in a bronze lancet frame, its eye sockets burning green; an iron
# plague cauldron on claw feet, its brew bubbling; an iron gothic lantern with a green flame; a leaning gravestone;
# solid stone corner blocks with a bronze cap and a skull boss; stone tabs with a pointed-arch end and plates edged in
# bronze. The engine's art (it rises out of a grave in plague mist, and rots away into a pile of bones): grave earth,
# a mist puff, a ghostly wisp, a clod of earth, four bones, a dust puff, and a dead rose petal for the snow. Light (glow,
# ember, mote, glint, line, edge, mist, wisp, dust) is white, its shape in the alpha, so the theme tints it; everything
# else is in its own colours. Lit from the top left: stone, bronze, bone and earth are height fields, coverage
# supersampled 4 x 4 at the edges, and shaded. Every random source is seeded: runs are byte-identical. Standard library
# only; the shared drawing helpers (PNG, height fields, checks) are tools/next_orc.py's, copied. Run from the addon's root:
#   python3 tools/next_undead.py              (everything, then the checks)
#   python3 tools/next_undead.py body crest   (only those)
#   python3 tools/next_undead.py preview      (ASCII previews of the shapes, from the files written)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Undead")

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


# --- Materials ------------------------------------------------------------------------------------------------------
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55: weathered violet-grey stone (and a lighter cut of it
# for the ornaments, so they read on the body), tarnished bronze going olive in its shadows, bone ivory, the plague's
# slime (a glowing green), cold iron, grave earth, a dead rose petal, rust, and a gravestone's paler grey.

BODY_MEAN = (0.16, 0.14, 0.17)
STONE = [(0.0, (0.022, 0.018, 0.032)), (0.3, (0.07, 0.06, 0.085)), (0.55, (0.16, 0.14, 0.172)),
         (0.8, (0.3, 0.275, 0.325)), (1.0, (0.52, 0.49, 0.56))]
CUT = [(0.0, (0.03, 0.025, 0.04)), (0.3, (0.1, 0.088, 0.115)), (0.55, (0.225, 0.2, 0.245)),
       (0.8, (0.39, 0.36, 0.42)), (1.0, (0.62, 0.58, 0.66))]
BRONZE = [(0.0, (0.03, 0.026, 0.012)), (0.3, (0.12, 0.105, 0.05)), (0.55, (0.33, 0.255, 0.125)),
          (0.8, (0.6, 0.48, 0.25)), (1.0, (0.92, 0.8, 0.5))]
BONE = [(0.0, (0.17, 0.13, 0.09)), (0.3, (0.46, 0.39, 0.29)), (0.55, (0.76, 0.69, 0.54)), (0.8, (0.9, 0.85, 0.7)),
        (1.0, (1.0, 0.97, 0.87))]
SLIME = [(0.0, (0.03, 0.14, 0.03)), (0.3, (0.12, 0.42, 0.07)), (0.55, (0.3, 0.74, 0.14)), (0.8, (0.6, 0.95, 0.35)),
         (1.0, (0.9, 1.0, 0.72))]
IRONC = [(0.0, (0.012, 0.012, 0.018)), (0.3, (0.05, 0.05, 0.065)), (0.55, (0.125, 0.12, 0.145)),
         (0.8, (0.27, 0.26, 0.3)), (1.0, (0.58, 0.56, 0.62))]
EARTH = [(0.0, (0.018, 0.014, 0.014)), (0.3, (0.055, 0.042, 0.038)), (0.55, (0.12, 0.095, 0.08)),
         (0.8, (0.23, 0.185, 0.145)), (1.0, (0.41, 0.35, 0.29))]
PETAL = [(0.0, (0.05, 0.008, 0.015)), (0.3, (0.16, 0.025, 0.04)), (0.55, (0.32, 0.06, 0.07)),
         (0.8, (0.5, 0.13, 0.12)), (1.0, (0.72, 0.28, 0.24))]
RUST = [(0.0, (0.04, 0.01, 0.01)), (0.3, (0.14, 0.04, 0.025)), (0.55, (0.3, 0.09, 0.05)), (0.8, (0.5, 0.17, 0.09)),
        (1.0, (0.78, 0.36, 0.2))]
TOMB = [(0.0, (0.04, 0.04, 0.05)), (0.3, (0.14, 0.14, 0.16)), (0.55, (0.3, 0.3, 0.33)), (0.8, (0.5, 0.5, 0.53)),
        (1.0, (0.75, 0.75, 0.78))]
BRASS = IRONC
SHADE = (0.008, 0.006, 0.014)
GREEN = (0.45, 0.9, 0.25)
GREEN_DEEP = (0.1, 0.35, 0.06)
MOSS = (0.5, 1.0, 0.36)


def stone_tone(seed, period_x=None, period_y=None, scale=1.0, size=8.0):
    """Weathered stone on its ramp: soft mottling. The noise repeats over the file's period."""
    px = max(1, int((period_x or 256) // size))
    py = max(1, int((period_y or 256) // size))
    n = Noise(seed, px, py)

    def tone(x, y):
        return scale * (0.09 * n.fbm(x / size, y / size, 3))

    def bump(x, y):
        return scale * 0.45 * n.fbm(x / size + 3, y / size + 5, 3)

    return tone, bump


def metal_tone(seed, size=10, amp=1.0):
    """Tarnish and dents on a bronze or iron ramp."""
    n = Noise(seed, 32, 32)

    def tone(x, y):
        return amp * 0.1 * n.fbm(x / size * 3, y / size * 3, 3)

    return tone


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


# --- Body -----------------------------------------------------------------------------------------------------------
# The body, 256 x 256, opaque, tiled both ways: weathered violet-grey ashlar. Eight courses of blocks 32 tall (each course
# its own joints, a few blocks wide, each block its own tilt and tone), mortar grooves and rounded edges, a soft weathered
# grain, a few hairline cracks, damp moss stains creeping down from the joints. Rescaled to BODY_MEAN.

def course_joints(seed):
    rng = random.Random(seed)
    rows = []
    for j in range(8):
        n = rng.choice((3, 4, 4))
        ws = [rng.uniform(0.7, 1.3) for _ in range(n)]
        tot = sum(ws)
        x = rng.uniform(0, 256)
        bounds = []
        for wv in ws:
            bounds.append(x % 256)
            x += wv / tot * 256
        bounds.sort()
        rows.append(bounds)
    return rows


def body():
    s = 256
    rows = course_joints(20111)
    rng = random.Random(20102)
    block_tilt = {}
    wr, pore, broad = Noise(20103, 8, 8), Noise(20104, 128, 128), Noise(20105, 4, 4)
    moss, stain = Noise(20107, 16, 32), Noise(20108, 8, 16)
    cracks = Lines(4.0)
    crng = random.Random(20109)
    for _ in range(3):
        x, y = crng.uniform(16, 240), crng.uniform(16, 240)
        a = crng.uniform(0, TAU)
        pts = [(x, y)]
        for _ in range(crng.randint(5, 9)):
            a += crng.uniform(-0.8, 0.8)
            x, y = clamp(x + 8 * math.cos(a), 6, 250), clamp(y + 8 * math.sin(a), 6, 250)
            pts.append((x, y))
        cracks.add(pts)
    cracks.build(s, s)
    H = [0.0] * (s * s)
    meta = [None] * (s * s)
    for y in range(s):
        j = y // 32
        ly = y % 32 + 0.5
        dyc = min(ly, 32 - ly)
        bounds = rows[j]
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            dx = min(abs(wrap_d(X - b, 256)) for b in bounds)
            # The block this pixel is in: the joint nearest behind it (wrapping).
            bi = min(range(len(bounds)), key=lambda k: (X - bounds[k]) % 256)
            key = (j, bi)
            if key not in block_tilt:
                block_tilt[key] = (rng.uniform(-0.012, 0.012), rng.uniform(-0.012, 0.012), rng.uniform(-0.012, 0.012))
            tx, ty, tn = block_tilt[key]
            g = min(dyc, dx)
            hh = -0.5 * math.exp(-(g / 0.9) ** 2) + 0.3 * smoothstep(0.0, 3.2, g)
            hh += 0.3 * wr.fbm(X / 24, Y / 24, 3) + 0.18 * pore.at(X / 2, Y / 2)
            hh += tx * ((X - bounds[bi]) % 256) + ty * (ly - 16)
            crack = smoothstep(1.1, 0.35, cracks.dist(X, Y))
            hh -= 0.45 * crack
            H[y * s + x] = hh
            meta[y * s + x] = (g, tn, crack)
    base = []
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            gx = (H[y * s + (x + 1) % s] - H[y * s + (x - 1) % s]) * 0.5
            gy = (H[((y + 1) % s) * s + x] - H[((y - 1) % s) * s + x]) * 0.5
            n = norm3(-gx * 0.9, -gy * 0.9, 1.0)
            g, tn, crack = meta[y * s + x]
            t = 0.55 + (dot_l(n) - LIGHT[2]) * 0.9 + 0.07 * broad.fbm(X / 64, Y / 64, 2) + tn
            t += 0.03 * stain.fbm(X / 32, Y / 16, 2)
            col = ramp(STONE, t)
            sp = 0.035 * dot_h(n) ** 14
            col = (col[0] + sp, col[1] + sp, col[2] + sp * 1.1)
            # Damp moss: streaks creeping down from the joints and along the cracks.
            mv = smoothstep(0.05, 0.55, moss.fbm(X / 16, Y / 8, 2)) * (0.3 + 0.7 * math.exp(-g / 7.0))
            mv = max(mv * 0.6, 0.2 * crack)
            lm = lum(col)
            col = mix(col, (lm * MOSS[0] * 0.9, lm * MOSS[1] * 1.55, lm * MOSS[2] * 0.7), 0.3 * clamp(mv))
            base.append(col)
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    n = s * s
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / n)
        chans[c][:] = [b[c] * k for b in base]
    return img.save("body.png")


# --- Frame ----------------------------------------------------------------------------------------------------------
# The frame, 64 x 256, tiled down (down the bag's inner side, the feather on its left): a stone pilaster (x 16 to 52) with
# a channel down it (x 35 to 41) of glowing slime between two bronze ribs, a bronze strap across it every 128 (y 64 and
# 192) with rivets, and toward the feather a tall pointed-arch window every 128 (y 0 and 128), its frame bronze, its glass
# dark with a green gleam at its sill. frame_outer.png: the same for the outer side (the windows pointing right), its
# height fields mirrored and shaded afresh, so it is still lit from the top left.

WIN_W, WIN_YS, WIN_R = 11.0, -9.0, 12.5


def frame_art(right):
    w, h = 64, 256
    img = Image(w, h)
    mp = (lambda x, y: (w - x, y)) if right else None

    def mx(x):
        return w - x if right else x

    tone, bump0 = stone_tone(20201, 64, 256, 1.0, 8.0)
    wins = []
    for cy in (0, 128, 256):
        wins.append(poly(lancet_pts(23.0, cy + 24, WIN_W, cy + WIN_YS, WIN_R)))

    def groove(x, y):
        return -1.5 * smoothstep(5.2, 3.6, abs(x - 38.0))

    def bump(x, y):
        return bump0(x, y) + groove(x, y)

    post = Forge()
    post.shape(lambda x, y: sd_box(x, y, 34.0, 128, 18.0, 200, 0.0), (15, -80, 53, 336), bevel=2.6, top=1.4,
               bump=bump)
    post.build(w, h)
    post.draw(img, CUT, shade=0.6, offset=(1.2, 1.6), blur=1.0, spec=0.14, gloss=14, gain=1.1, mapping=mp,
              tone=(lambda x, y: tone(w - x, y)) if right else tone)

    # The windows' glass: dark, a green gleam up from each sill.
    def glass(x, y):
        x = mx(x)
        return max(cover(sd(x, y) + 1.2, 0.8) for sd, _ in wins)

    shade_in(img, glass, 0.86)
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if img.a[i] > 0 and glass(x + 0.5, y + 0.5) > 0.5:
                gx = mx(x + 0.5) - 23.0
                best = min(math.hypot(gx * 1.3, (y + 0.5 - (cy + 23.0)) * 0.8) for cy in (0, 128, 256))
                img.lighten(i, GREEN, 0.55 * math.exp(-(best / 7.0) ** 2))
    # The slime channel and its glow on the stone round it.
    sl = Forge()
    sl.bar([(38.0, -20), (38.0, 276)], 2.2, 2.2, -1.0)
    for k in range(5):
        by = 20 + 52 * k
        sl.dome(37 + (k % 3) * 1.2, by, 1.5 + (k % 2) * 0.5, -0.4)
    sl.build(w, h)
    sw = Noise(20202, 8, 32)
    sl.draw(img, SLIME, shade=0.0, spec=0.5, gloss=22, mapping=mp,
            tone=lambda x, y: 0.0 + 0.14 * math.sin(y * 0.09 + 1.0) + 0.12 * sw.fbm(x / 3, y / 9, 2))
    spill(img, lambda x, y: abs(mx(x) - 38.0) - 2.2, GREEN, 0.26, 4.5)
    # The ribs and the straps, and the windows' frames.
    m = Forge()
    for rx in (32.6, 43.4):
        m.bar([(rx, -20), (rx, 276)], 1.5, 1.5, 0.2)
    for k in range(-1, 3):
        cy = 64 + 128 * k
        m.shape(lambda x, y, cy=cy: sd_box(x, y, 34.0, cy, 22.0, 5.5, 1.2), (11, cy - 7, 57, cy + 7), bevel=1.3,
                top=1.2, z=0.7)
        for rx in (17.5, 50.5):
            m.dome(rx, cy, 1.9, 1.5)
        m.dome(38.0, cy, 2.2, 1.6)
    for sd, box in wins:
        m.shape(lambda x, y, sd=sd: abs(sd(x, y) + 1.0) - 1.1, (box[0] - 3, box[1] - 3, box[2] + 3, box[3] + 3),
                bevel=0.7, top=1.0, z=0.5)
    m.build(w, h)
    m.draw(img, BRONZE, shade=0.55, offset=(0.9, 1.3), blur=0.8, spec=0.6, gloss=22, mapping=mp,
           tone=metal_tone(20203))
    return img


def frame():
    frame_art(False).save("frame.png")
    return frame_art(True).save("frame_outer.png")


# --- Top and base ---------------------------------------------------------------------------------------------------
# The top, 256 x 64, tiled across (along the bag's top): a cornice beam of cut stone (y 32 to 58) carrying a blind arcade, two
# pointed arches every 64 (x 16 and 48, 24 wide, their glass dark with a gleam of green at the sill), under a bronze
# rail (y 31.5); crocketed pinnacles rise off the piers every 64 (x 0), tipped with a bronze ball, the one at 128 broken
# off short and the one at 192 chipped, chips bitten out of the beam. Clear above the pinnacles and below the beam.

ARCH_W, ARCH_YS, ARCH_R, ARCH_BASE = 24.0, 52.0, 17.0, 58.0


def top():
    w, h = 256, 64
    img = Image(w, h)
    tone, bump = stone_tone(20301, 256, 64, 1.0, 8.0)
    bites = [(61.0, 32.0, 4.0), (143.0, 33.0, 3.2), (239.0, 32.5, 3.6), (118.0, 58.0, 2.5)]

    def beam_sdf(x, y):
        d = sd_box(x, y, 128, 45.0, 200, 13.0, 0.0)
        for bx, by, br in bites:
            d = max(d, br - math.hypot(x - bx, y - by))
        return d

    beam = Forge()
    beam.shape(beam_sdf, (-80, 32, 336, 58), bevel=2.4, top=1.3, bump=bump)
    beam.build(w, h)
    beam.draw(img, CUT, shade=0.6, offset=(1.2, 1.6), blur=1.0, spec=0.14, gloss=14, gain=1.1, tone=tone)
    arches = []
    cxs = []
    for k in range(4):
        for cx in (16.0 + 64 * k, 48.0 + 64 * k):
            cxs.append(cx)
            arches.append(poly(lancet_pts(cx, ARCH_BASE, ARCH_W, ARCH_YS, ARCH_R)))

    def glass(x, y):
        return max(cover(sd(x, y) + 1.0, 0.8) for sd, _ in arches)

    shade_in(img, glass, 0.88)
    for y in range(38, 60):
        for x in range(w):
            i = y * w + x
            if img.a[i] > 0 and glass(x + 0.5, y + 0.5) > 0.5:
                best = min(math.hypot((x + 0.5 - cx) * 1.2, (y + 0.5 - 57.5) * 0.7) for cx in cxs)
                img.lighten(i, GREEN, 0.5 * math.exp(-(best / 6.5) ** 2))
    st = Forge()
    for k in range(4):
        cx = 64.0 * k
        if k == 2:
            # Broken off short, a jagged top.
            st.facets([(cx - 6, 32), (cx + 6, 32), (cx + 4.5, 21), (cx + 1.5, 18.5), (cx - 0.5, 20.5), (cx - 3, 17.5),
                       (cx - 4.6, 22)], bevel=0.7, top=0.5, ridge=0.2)
        else:
            tip = 5.5 if k != 3 else 7.0
            st.facets([(cx - 6, 32), (cx + 6, 32), (cx + 3.6, 15), (cx, tip), (cx - 3.6, 15)], bevel=0.7, top=0.5,
                      ridge=0.45)
            for sgn in (-1, 1):
                st.dome(cx + sgn * 3.8, 17.5, 1.5, 0.3)
                st.dome(cx + sgn * 4.4, 24.0, 1.7, 0.3)
        st.dome(cx + 32, 30.5, 2.6, 0.4)
    st.tile(256)
    st.build(w, h)
    st.draw(img, CUT, shade=0.55, offset=(1.1, 1.5), blur=0.9, spec=0.18, gloss=16, gain=1.15, tone=tone)
    m = Forge()
    m.bar([(-30, 31.5), (290, 31.5)], 2.1, 2.1, 0.4)
    m.bar([(-30, 57.6), (290, 57.6)], 1.0, 1.0, 0.3)
    for k in (0, 1, 3):
        m.dome(64.0 * k, 5.6 if k != 3 else 7.2, 2.1, 0.5)
    for k in range(4):
        m.dome(64.0 * k + 32, 31.5, 3.0, 0.7)
    m.tile(256)
    m.build(w, h)
    m.draw(img, BRONZE, shade=0.5, offset=(1.0, 1.4), blur=0.8, spec=0.6, gloss=22, tone=metal_tone(20302))
    return img.save("top.png")


# The base, 256 x 32, tiled across (along the bag's bottom): a sill of cracked cut stone (y 6 to 22) in three slabs (joints
# at x 0, 86 and 171, a crack across each), the plague's slime showing in the joints and the cracks and running in a glowing
# line under it (y 25), with a drip hanging at each joint.

def base():
    w, h = 256, 32
    img = Image(w, h)
    tone, bump0 = stone_tone(20401, 256, 32, 1.0, 8.0)
    joints = (0.0, 86.0, 171.0)
    cr = Noise(20402, 16, 4)

    def crack_x(k, y):
        return joints[k] + 43.0 + 7.0 * cr.fbm(y / 6 + k * 3, 0.5, 2)

    slabs = Forge()
    for k in range(3):
        x0, x1 = joints[k] + 1.6, (joints[k + 1] if k < 2 else 256.0) - 1.6
        slabs.shape(lambda x, y, x0=x0, x1=x1, k=k: max(sd_box(x, y, (x0 + x1) / 2, 14.0, (x1 - x0) / 2, 8.0, 1.5),
                                                       0.55 - abs(x - crack_x(k, y))),
                    (x0, 6, x1, 22), bevel=1.9, top=1.2, bump=bump0)
    slabs.tile(256)
    slabs.build(w, h)
    slabs.draw(img, CUT, shade=0.55, offset=(1.0, 1.5), blur=0.9, spec=0.14, gloss=14, gain=1.05, tone=tone)

    def slime_d(x, y):
        d = abs(y - 25.5) - 0.8
        for jx in joints + (256.0,):
            dx = abs(x - jx)
            if 5.0 < y < 23.0:
                d = min(d, dx - 0.4)
            if 25 < y < 30.5:
                d = min(d, max(dx - 0.9 * (1 - clamp((y - 25) / 5.5)), 0.0))
        for k in range(3):
            if 6 < y < 22:
                d = min(d, abs(x - crack_x(k, y)) - 0.2)
        return d

    halo_over(img, slime_d, GREEN, 0.5, 3.0)
    for y in range(h):
        for x in range(w):
            d = slime_d(x + 0.5, y + 0.5)
            c = cover(d, 0.8)
            if c > 0:
                img.over(y * w + x, ramp(SLIME, 0.9 - 0.55 * clamp(-d / 1.0 + 0.2)), c * 0.95)
    return img.save("base.png")



# --- Skulls ---------------------------------------------------------------------------------------------------------
# One skull for the corners, the emblem and the engine's bones, in its own frame: size s (its cranium about 0.8 s across),
# its middle at (cx, cy): a cranium, cheekbones and an upper jaw as one shape with its eye sockets, nose and (from a
# size of 20 up) a crack cut out of it, a lower jaw a hair's breadth under it, teeth as thin gaps from 40 up.

def skull_sdfs(cx, cy, s, crack=True):
    def head(x, y):
        return min(sd_ellipse(x, y, cx, cy - 0.1 * s, 0.37 * s, 0.36 * s),
                   sd_ellipse(x, y, cx, cy + 0.16 * s, 0.30 * s, 0.20 * s),
                   sd_box(x, y, cx, cy + 0.27 * s, 0.20 * s, 0.085 * s, 0.04 * s))

    sockets = [(cx - 0.15 * s, cy + 0.05 * s), (cx + 0.15 * s, cy + 0.05 * s)]
    nose = [(cx, cy + 0.14 * s), (cx - 0.05 * s, cy + 0.26 * s), (cx + 0.05 * s, cy + 0.26 * s)]
    crack_pts = [(cx + 0.02 * s, cy - 0.46 * s), (cx - 0.02 * s, cy - 0.36 * s), (cx + 0.08 * s, cy - 0.27 * s),
                 (cx + 0.03 * s, cy - 0.17 * s), (cx + 0.1 * s, cy - 0.08 * s)]
    tx = [cx + k * 0.065 * s for k in (-2, -1, 0, 1, 2)]

    def holes(x, y):
        d = min(sd_ellipse(x, y, sockets[0][0], sockets[0][1], 0.092 * s, 0.088 * s),
                sd_ellipse(x, y, sockets[1][0], sockets[1][1], 0.092 * s, 0.088 * s), sd_poly(x, y, nose))
        if crack and s >= 20:
            for i in range(1, len(crack_pts)):
                d = min(d, sd_segment(x, y, *crack_pts[i - 1], *crack_pts[i]) - 0.016 * s)
        if s >= 40:
            for t in tx:
                d = min(d, sd_box(x, y, t, cy + 0.325 * s, 0.009 * s, 0.032 * s))
        return d

    def main(x, y):
        return max(head(x, y), -holes(x, y))

    def jaw(x, y):
        d = sd_box(x, y, cx, cy + 0.43 * s, 0.19 * s, 0.055 * s, 0.03 * s)
        if s >= 40:
            for t in tx:
                d = max(d, -sd_box(x, y, t, cy + 0.41 * s, 0.009 * s, 0.03 * s))
        return d

    return main, jaw, sockets


def draw_skull(img, cx, cy, s, material=None, seed=21001, eyes=True, shade=0.55, crack=True):
    material = material or BONE
    main, jaw, sockets = skull_sdfs(cx, cy, s, crack)
    pit = Noise(seed, 32, 32)
    f = Forge()
    b = max(0.9, 0.06 * s)
    f.shape(main, (cx - 0.45 * s, cy - 0.5 * s, cx + 0.45 * s, cy + 0.4 * s), bevel=b, top=0.07 * s, ridge=0.02 * s,
            bump=lambda x, y: 0.015 * s * pit.fbm(x / 3, y / 3, 2))
    f.shape(jaw, (cx - 0.22 * s, cy + 0.36 * s, cx + 0.22 * s, cy + 0.5 * s), bevel=b * 0.8, top=0.05 * s)
    f.build(img.w, img.h)
    f.draw(img, material, shade=shade, offset=(0.05 * s + 0.4, 0.07 * s + 0.5), blur=0.5 + 0.02 * s, spec=0.3, gloss=18,
           gain=1.1, tone=lambda x, y: 0.06 * pit.fbm(x / 6 + 9, y / 6, 3) - 0.1 * smoothstep(0.1 * s, 0.5 * s,
                                                                                                  y - cy) * 0.5)
    if eyes:
        eye_glow(img, sockets, 0.092 * s, 0.088 * s)


def eye_glow(img, sockets, rx, ry):
    """Green fire in a skull's sockets: a hot core in a deep green, a soft light on the bone round it."""
    for ex, ey in sockets:
        for y in range(max(0, int(ey - ry * 2.6)), min(img.h, int(ey + ry * 2.6) + 1)):
            for x in range(max(0, int(ex - rx * 2.6)), min(img.w, int(ex + rx * 2.6) + 1)):
                X, Y = x + 0.5, y + 0.5
                i = y * img.w + x
                d = sd_ellipse(X, Y, ex, ey, rx, ry)
                r = math.hypot((X - ex) / rx, (Y - ey) / ry)
                if d < 0.6:
                    c = ramp(SLIME, 0.25 + 0.75 * (1 - clamp(r)) ** 1.4)
                    img.over(i, c, cover(d, 0.9))
                elif img.a[i] > 0:
                    img.lighten(i, GREEN, 0.4 * math.exp(-(d / (rx * 0.9)) ** 2))


# --- Corners --------------------------------------------------------------------------------------------------------
# A small bag's corners, 64 x 64: a solid dark stone block 44 across (10 to 54) that caps the joint where the top, the
# posts and the base end (they run under it): bevelled edges, a raised bronze rim inset along them with a rivet at each of its
# corners, a bronze cap across the corner that points out of the bag, a pointed bronze finial out of that corner (its tip
# 3.4 in from the file's corner), and in the middle a small skull in a bronze ring over a dark recess. Each corner its
# own drawing, lit from the top left.

CORNER_LO, CORNER_HI = 10.0, 54.0


def corners():
    s, c, hw = 64, 32.0, (CORNER_HI - CORNER_LO) / 2
    r = hw - 4.5
    for name, sx, sy in (("corner_tl.png", -1, -1), ("corner_tr.png", 1, -1), ("corner_bl.png", -1, 1),
                         ("corner_br.png", 1, 1)):
        seed = 21101 + sx + 3 * sy
        img = Image(s, s)
        sp = Forge()
        sp.spike((c + sx * 26.6, c + sy * 26.6), (c + sx * 17.0, c + sy * 17.0), 3.6, ridge=0.7)
        sp.dome(c + sx * 26.0, c + sy * 26.0, 1.4, 0.3)
        sp.build(s, s)
        sp.draw(img, BRONZE, shade=0.5, offset=(1.0, 1.4), blur=0.9, spec=0.6, gloss=24, tone=metal_tone(seed))
        tone, bump = stone_tone(seed + 1, 64, 64, 1.0, 8.0)
        cap = Forge()
        cap.shape(lambda x, y: sd_box(x, y, c, c, hw, hw, 2.0), (CORNER_LO, CORNER_LO, CORNER_HI, CORNER_HI),
                  bevel=2.6, top=1.5, ridge=0.02, bump=bump)
        cap.build(s, s)
        cap.draw(img, CUT, shade=0.6, offset=(1.2, 1.7), blur=1.0, spec=0.2, gloss=16, gain=1.15,
                 tone=lambda x, y: tone(x, y) - 0.1)
        # The dark recess the skull sits in, a green light at its foot.
        shade_in(img, lambda x, y: cover(math.hypot(x - c, y - c) - 11.0, 0.9), 0.82)
        for y in range(s):
            for x in range(s):
                i = y * s + x
                if img.a[i] > 0 and math.hypot(x + 0.5 - c, y + 0.5 - c) < 11.5:
                    img.lighten(i, GREEN, 0.3 * math.exp(-(math.hypot(x + 0.5 - c, y + 0.5 - c - 9.0) / 6.0) ** 2))
        draw_skull(img, c, c - 1.0, 17.0, seed=seed + 2, shade=0.5, crack=False)
        g = Forge()
        g.shape(lambda x, y: abs(sd_box(x, y, c, c, r, r, 1.2)) - 0.9, (c - r - 2, c - r - 2, c + r + 2, c + r + 2),
                bevel=0.7, top=0.8, z=0.4, ridge=0.1)
        for ax in (-1, 1):
            for ay in (-1, 1):
                g.dome(c + ax * r, c + ay * r, 2.0, 0.6)
        g.shape(lambda x, y: abs(math.hypot(x - c, y - c) - 11.4) - 1.0, (c - 14, c - 14, c + 14, c + 14), bevel=0.7,
                top=0.8, z=0.5)
        # The cap across the corner that points out of the bag.
        k = 12.0
        g.facets([(c + sx * hw, c + sy * (hw - 17.0 - k)), (c + sx * hw, c + sy * hw), (c + sx * (hw - 17.0 - k),
                                                                                         c + sy * hw)],
                 bevel=0.8, top=0.6, z=0.5, ridge=0.5)
        g.build(s, s)
        g.draw(img, BRONZE, shade=0.55, offset=(0.9, 1.3), blur=0.8, spec=0.65, gloss=24, tone=metal_tone(seed + 3))
        img.save(name)


# --- Emblem ---------------------------------------------------------------------------------------------------------
# The crest, 128 x 128: a cracked skull in a bronze lancet frame (a pointed arch, the theme's own design, no copy of any
# crest): a stone plate cut to the arch with a bronze ring round its opening, rivets between, a finial ball at its apex,
# the opening dark with a green light behind the skull and a rose window of green glass above it, the skull's sockets
# burning green. The lancet is 84 across (22 to 106) and 102 tall (16 to 118). Lit from the top left.

CREST_W, CREST_BASE, CREST_YS, CREST_R = 84.0, 113.0, 75.0, 70.0


def crest():
    s, c = 128, 64.0
    img = Image(s, s)
    pts = lancet_pts(c, CREST_BASE, CREST_W, CREST_YS, CREST_R, 30)
    L, box = poly(pts)
    tone, bump = stone_tone(21201, 128, 128, 1.0, 8.0)
    plate = Forge()
    plate.shape(lambda x, y: L(x, y) - 7.0, (box[0] - 8, box[1] - 8, box[2] + 8, box[3] + 8), bevel=2.8, top=1.6,
                bump=bump)
    plate.build(s, s)
    plate.draw(img, CUT, shade=0.65, offset=(1.5, 2.0), blur=1.4, spec=0.2, gloss=16, tone=tone)
    # The opening: dark, a green light rising behind the skull.
    cy_sk = 81.0
    for y in range(s):
        for x in range(s):
            d = L(x + 0.5, y + 0.5)
            if d > 0.5:
                continue
            i = y * s + x
            glow = math.exp(-(math.hypot((x + 0.5 - c) * 0.9, (y + 0.5 - cy_sk) * 0.75) / 30.0) ** 2)
            col = mix((0.018, 0.014, 0.03), (0.06, 0.2, 0.05), glow * 0.95)
            col = mix(col, (0.0, 0.0, 0.0), 0.35 * smoothstep(-6, 0, d) * 0)
            img.over(i, col, cover(d, 0.9))
            # The lip of the ring casts a shade on its inner top left.
            lip = L(x + 0.5 + 1.8, y + 0.5 + 2.2)
            if lip > -0.5:
                img.darken(i, 0.5 * smoothstep(-0.5, 2.5, lip))
    # The rose window above the skull.
    rw = Forge()
    rw.shape(lambda x, y: abs(math.hypot(x - c, y - 38.0) - 9.4) - 1.3, (c - 13, 25, c + 13, 51), bevel=0.8, top=0.9,
             z=0.4)
    for k in range(6):
        a = TAU * k / 6 + 0.5
        rw.bar([(c + 1.2 * math.cos(a), 38.0 + 1.2 * math.sin(a)), (c + 9.0 * math.cos(a), 38.0 + 9.0 * math.sin(a))],
               0.65, 0.65, 0.3)
    rw.dome(c, 38.0, 1.8, 0.5)
    rw.build(s, s)
    for y in range(26, 51):
        for x in range(50, 79):
            d = math.hypot(x + 0.5 - c, y + 0.5 - 38.0)
            if d < 9.0:
                img.over(y * s + x, ramp(SLIME, 0.3 + 0.55 * (1 - d / 9.0)), 0.95 * cover(d - 8.8, 0.8))
    draw_skull(img, c, cy_sk, 52.0, seed=21202, shade=0.6)
    rw.draw(img, BRONZE, shade=0.5, offset=(0.8, 1.1), blur=0.7, spec=0.6, gloss=22)
    ring = Forge()
    ring.shape(lambda x, y: abs(L(x, y)) - 1.9, (box[0] - 4, box[1] - 4, box[2] + 4, box[3] + 4), bevel=1.2, top=1.4,
               z=0.6)
    # Rivets between the ring and the plate's edge, and a ball at the apex.
    for i in range(3, len(pts) - 3, 6):
        px, py = pts[i]
        ax, ay = pts[i - 1]
        bx, by = pts[i + 1]
        tx, ty = bx - ax, by - ay
        ln = math.hypot(tx, ty) or 1.0
        nx, ny = ty / ln, -tx / ln
        if (px + nx - c) ** 2 + (py + ny - 76) ** 2 < (px - c) ** 2 + (py - 76) ** 2:
            nx, ny = -nx, -ny
        if py < CREST_BASE - 6:
            ring.dome(px + nx * 4.6, py + ny * 4.6, 1.5, 0.5)
    ring.dome(c, 5.6, 3.2, 0.9)
    ring.bar([(c, 8.0), (c, 11.5)], 1.3, 1.3, 0.6)
    ring.build(s, s)
    ring.draw(img, BRONZE, shade=0.6, offset=(1.2, 1.7), blur=1.0, spec=0.65, gloss=22, tone=metal_tone(21203))
    return img.save("crest.png")


def glow():
    s = 128
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 64, y + 0.5 - 64)
            img.a[y * s + x] = math.exp(-(d / 26.0) ** 2) * (1 - smoothstep(52.0, 62.0, d))
    return img.save("glow.png")


# --- Cauldron and its brew ------------------------------------------------------------------------------------------
# The plague cauldron, 128 x 128: a squat iron pot (belly 84 across, its mouth an ellipse at y 57) on three claw feet,
# a thick rim, two rows of rivets, ring handles on its sides; its mouth a dark green well. brew.png: the same canvas,
# own colours with alpha: a bubbling green surface in the mouth (Flicker), a halo of light round it, and fumes curling
# up off it.

FUME = [(0.0, (0.1, 0.36, 0.08)), (0.3, (0.26, 0.62, 0.14)), (0.6, (0.52, 0.86, 0.32)), (1.0, (0.86, 1.0, 0.72))]
POT = dict(cx=64.0, cy=82.0, rx=42.0, ry=27.0, top=57.0)
MOUTH = (64.0, 57.0, 33.0, 6.8)


def cauldron():
    s = 128
    img = Image(s, s)
    n = Noise(21301, 32, 32)
    legs = Forge()
    for sgn in (-1, 1):
        p = bezier((64 + sgn * 30, 96.0), (64 + sgn * 40, 104.0), (64 + sgn * 44, 112.0), (64 + sgn * 38, 116.0), 14)
        legs.bar(p, 4.6, 2.6, 0.0)
        legs.bar(bezier((64 + sgn * 38, 116.0), (64 + sgn * 34, 117.5), (64 + sgn * 31, 116.0), (64 + sgn * 31, 113.0), 8),
                 2.4, 1.0, 0.0)
    legs.bar(bezier((64, 100.0), (64, 108.0), (64, 112.0), (64, 117.0), 8), 5.0, 3.0, 0.0)
    legs.bar(bezier((64, 117.0), (60, 118.5), (57, 117.0), (57, 114.0), 8), 2.4, 1.0, 0.0)
    legs.build(s, s)
    legs.draw(img, IRONC, shade=0.55, offset=(1.1, 1.5), blur=0.9, spec=0.5, gloss=22, tone=metal_tone(21302))

    def pot(x, y):
        return max(sd_ellipse(x, y, POT["cx"], POT["cy"], POT["rx"], POT["ry"]), POT["top"] - y)

    body_ = Forge()
    body_.shape(pot, (20, 55, 108, 110), bevel=5.0, top=3.2, ridge=0.0,
                bump=lambda x, y: 0.25 * n.fbm(x / 4, y / 4, 3))
    body_.build(s, s)
    body_.draw(img, IRONC, shade=0.6, offset=(1.3, 1.8), blur=1.2, spec=0.5, gloss=20, gain=1.2,
               tone=lambda x, y: 0.09 * n.fbm(x / 5 + 9, y / 5, 3) - 0.06)
    mx_, my_, mrx, mry = MOUTH
    # The mouth: a deep green well (the brew's light shows through when it flickers down).
    for y in range(int(my_ - mry - 2), int(my_ + mry + 3)):
        for x in range(int(mx_ - mrx - 2), int(mx_ + mrx + 3)):
            d = sd_ellipse(x + 0.5, y + 0.5, mx_, my_, mrx, mry)
            if d < 0.6:
                r = math.hypot((x + 0.5 - mx_) / mrx, (y + 0.5 - my_) / mry)
                col = ramp(SLIME, 0.08 + 0.3 * (1 - clamp(r)) ** 1.5 + 0.05 * n.fbm(x / 4, y / 4, 2))
                img.over(y * s + x, col, cover(d, 0.9))
    rim = Forge()
    rim.shape(lambda x, y: abs(sd_ellipse(x, y, mx_, my_, mrx + 3.0, mry + 2.2)) - 3.0, (22, 46, 106, 68), bevel=2.2,
              top=2.4, z=0.8)
    for k in range(-5, 6):
        u = k * 0.24
        rim.dome(64 + 40.0 * math.sin(u), 69.0 + 7.5 * math.cos(u), 1.8, 1.0)
        rim.dome(64 + 41.5 * math.sin(u), 88.0 + 8.5 * math.cos(u), 1.8, 1.0)
    for sgn in (-1, 1):
        for cy_ in (72.0,):
            rim.shape(lambda x, y, sgn=sgn: sd_box(x, y, 64 + sgn * 42.0, 74.0, 3.5, 5.0, 1.0),
                      (64 + sgn * 42 - 5, 68, 64 + sgn * 42 + 5, 80), bevel=1.0, top=1.6, z=1.0)
            rim.shape(lambda x, y, sgn=sgn: abs(math.hypot(x - (64 + sgn * 51.0), y - 76.0) - 7.0) - 2.0,
                      (64 + sgn * 51 - 11, 65, 64 + sgn * 51 + 11, 87), bevel=0.9, top=1.4, z=0.6)
    rim.build(s, s)
    rim.draw(img, IRONC, shade=0.55, offset=(1.0, 1.4), blur=0.9, spec=0.6, gloss=22, tone=metal_tone(21303))
    return img.save("cauldron.png")


def brew():
    s = 128
    img = Image(s, s)
    n = Noise(21311, 32, 32)
    mx_, my_, mrx, mry = MOUTH
    # Fumes first (behind the surface's light): ragged plumes curling up.
    f = Fire(s, s, 21312)
    rng = random.Random(21313)
    for k in range(5):
        bx = 38.0 + 13.0 * k + rng.uniform(-3, 3)
        mid = 1 - abs(k - 2) / 3.0
        hgt = 26 + 28 * mid + rng.uniform(-4, 4)
        sway = rng.uniform(-14, 14)
        pts = bezier((bx, 54.0), (bx + sway * 0.3, 54 - hgt * 0.35), (bx - sway * 0.8, 54 - hgt * 0.7),
                     (bx + sway, 54 - hgt), 16)
        f.stroke(pts, lambda t, m=mid: (3.2 + 2.6 * m) * (0.55 + 0.9 * t) * (1 - 0.35 * t), lambda t: 0.9 - 0.6 * t,
                 rag=0.55, grain=5.0, soft=2.4)
    f.render(img, halo=4.0, halo_a=0.32, ramp_=FUME, edge_fade=7.0)
    for y in range(s):
        for x in range(s):
            i = y * s + x
            img.a[i] *= 0.62
    # The light the pot throws up over its own rim.
    for y in range(s):
        for x in range(s):
            d = sd_ellipse(x + 0.5, y + 0.5, mx_, my_, mrx + 4, mry + 3)
            g = 0.3 * math.exp(-(max(d, 0) / 6.0) ** 2) * (y < 66)
            if g > 0.01 and d > 0:
                img.over(y * s + x, (0.4, 0.85, 0.25), g)
    # The bubbling surface.
    for y in range(int(my_ - mry - 2), int(my_ + mry + 3)):
        for x in range(int(mx_ - mrx - 2), int(mx_ + mrx + 3)):
            d = sd_ellipse(x + 0.5, y + 0.5, mx_, my_, mrx - 0.8, mry - 0.5)
            if d < 0.6:
                r = math.hypot((x + 0.5 - mx_) / mrx, (y + 0.5 - my_) / mry)
                sw = n.fbm(x / 5, y / 2.5, 3)
                t = 0.45 + 0.35 * (1 - r) + 0.2 * sw
                img.over(y * s + x, ramp(SLIME, t), cover(d, 0.9) * 0.97)
    bub = Forge()
    rb = random.Random(21314)
    for k in range(9):
        a = rb.uniform(0, TAU)
        rr = rb.uniform(0, 0.8)
        bx, by = mx_ + mrx * rr * math.cos(a) * 0.9, my_ + mry * rr * math.sin(a) * 0.9
        bub.dome(bx, by, rb.uniform(1.2, 2.8), 0.0)
    bub.build(s, s)
    bub.draw(img, SLIME, shade=0.0, spec=0.7, gloss=18, tone=lambda x, y: 0.25)
    return img.save("brew.png")


# --- Lantern --------------------------------------------------------------------------------------------------------
# An iron gothic street lantern on its chain, 128 x 128, hung from the top (x 64): a ring and two links, a pitched roof with
# a finial, a cage of posts round a pointed-arch window of glowing green glass with a green flame in it, a cup below
# ending in a point. Sways about its top in the theme.

def lantern():
    s = 128
    img = Image(s, s)
    c = 64.0
    pts = lancet_pts(c, 98.0, 36.0, 68.0, 28.0, 16)
    L, box = poly(pts)
    for y in range(40, 100):
        for x in range(40, 90):
            d = L(x + 0.5, y + 0.5)
            if d > 0.5:
                continue
            gl = math.exp(-(math.hypot((x + 0.5 - c) * 1.1, (y + 0.5 - 84.0) * 0.8) / 22.0) ** 2)
            img.over(y * s + x, ramp(SLIME, 0.12 + 0.6 * gl), cover(d, 0.9))
    f = Fire(s, s, 21401)
    f.stroke([(c, 95.0), (c + 0.5, 80.0), (c - 0.5, 70.0)], lambda t: 7.0 * (1 - t) ** 0.7 + 0.5, lambda t: 1.0 - 0.8 * t,
             rag=0.35, grain=4.0)
    f.stroke([(c, 96.0), (c, 86.0)], lambda t: 9.0 * (1 - t) ** 0.6, lambda t: 1.0, rag=0.2)
    f.render(img, halo=2.8, halo_a=0.3, ramp_=FUME, edge_fade=3.0)
    # What is not glass is cut back to the lancet (the flame stays inside it).
    for y in range(s):
        for x in range(s):
            if 40 <= x < 90 and 40 <= y < 100 and L(x + 0.5, y + 0.5) > 0.5:
                i = y * s + x
                img.a[i] = 0.0
    m = Forge()
    # Chain.
    m.shape(lambda x, y: abs(sd_ellipse(x, y, c, 4.0, 4.2, 3.6)) - 1.0, (c - 7, 0, c + 7, 9), bevel=0.6, top=0.9)
    for k, (cy_, rx) in enumerate(((11.0, 2.2), (17.5, 1.0))):
        m.shape(lambda x, y, cy_=cy_, rx=rx: abs(sd_ellipse(x, y, c, cy_, rx + 0.8, 3.8)) - 0.85,
                (c - 5, cy_ - 6, c + 5, cy_ + 6), bevel=0.5, top=0.8)
    # Roof, its eaves and finial.
    m.facets([(c - 25.0, 45.0), (c + 25.0, 45.0), (c, 21.0)], bevel=0.8, top=0.6, ridge=0.5)
    m.shape(lambda x, y: sd_box(x, y, c, 46.0, 27.0, 2.2, 1.0), (c - 29, 43, c + 29, 49), bevel=1.0, top=1.2, z=0.4)
    m.dome(c, 19.5, 3.0, 0.5)
    m.bar([(c, 22.0), (c, 26.0)], 1.0, 1.0, 0.4)
    # The cage.
    for px_ in (c - 18.5, c + 18.5):
        m.bar([(px_, 48.0), (px_, 98.0)], 2.1, 2.1, 0.2)
    m.bar([(c, 52.0), (c, 98.0)], 1.0, 1.0, 0.1)
    m.shape(lambda x, y: abs(L(x, y) + 0.8) - 1.0, (box[0] - 2, box[1] - 2, box[2] + 2, box[3] + 2), bevel=0.6, top=0.8,
            z=0.3)
    m.bar([(c - 20.0, 72.0), (c + 20.0, 72.0)], 1.0, 1.0, 0.1)
    m.shape(lambda x, y: sd_box(x, y, c, 99.0, 23.0, 2.0, 0.8), (c - 26, 96, c + 26, 102), bevel=0.9, top=1.1, z=0.4)
    # The cup and its point.
    m.facets([(c - 22.0, 101.0), (c + 22.0, 101.0), (c + 11.0, 111.0), (c - 11.0, 111.0)], bevel=0.8, top=0.5,
             ridge=0.3)
    m.spike((c, 120.0), (c, 110.0), 4.5, ridge=0.6)
    m.dome(c, 105.0, 1.5, 0.8)
    m.build(s, s)
    m.draw(img, IRONC, shade=0.55, offset=(1.1, 1.5), blur=0.9, spec=0.55, gloss=22, tone=metal_tone(21402))
    return img.save("lantern.png")


# --- Tombstone ------------------------------------------------------------------------------------------------------
# A leaning gravestone at the foot of the feather, 128 x 128: a round-topped slab of weathered grey stone (50 across, 70
# tall) tilted 7 degrees, a crack through it, a chip off one corner, a cross and two lines of lettering cut into it, moss
# creeping up from a mound of grave earth, a few blades of dead grass in front.

def tombstone():
    s = 128
    img = Image(s, s)
    n = Noise(21501, 32, 32)
    mound = Forge()
    mound.shape(lambda x, y: max(sd_ellipse(x, y, 64, 112, 50, 12), y - 119.0), (12, 98, 116, 122), bevel=5.0, top=2.5,
                bump=lambda x, y: 0.5 * n.fbm(x / 3, y / 3, 3))
    mound.build(s, s)
    mound.draw(img, EARTH, shade=0.5, offset=(1.0, 1.4), blur=1.0, spec=0.05, gloss=10, gain=1.1,
               tone=lambda x, y: 0.1 * n.fbm(x / 4 + 4, y / 4, 3))
    ang = math.radians(7.0)
    ca, sa = math.cos(ang), math.sin(ang)
    ox, oy = 62.0, 112.0

    def loc(x, y):
        dx, dy = x - ox, y - oy
        return dx * ca + dy * sa, -dx * sa + dy * ca

    crack_pts = [(-13.0, -76.0), (-16.0, -62.0), (-11.0, -50.0), (-15.0, -38.0), (-10.0, -24.0)]

    def stone(x, y):
        u, v = loc(x, y)
        d = min(sd_box(u, v, 0.0, -29.0, 25.0, 29.0, 0.0), math.hypot(u, v + 58.0) - 25.0)
        d = max(d, v)
        # A chip off the right shoulder, a crack through it.
        d = max(d, 5.0 - math.hypot(u - 24.0, v + 50.0))
        for i in range(1, len(crack_pts)):
            d = max(d, 0.6 - sd_segment(u, v, *crack_pts[i - 1], *crack_pts[i]))
        return d

    def carve(x, y):
        u, v = loc(x, y)
        d = min(sd_box(u, v, 0.0, -44.0, 2.4, 11.0), sd_box(u, v, 0.0, -49.0, 8.0, 2.4))
        for ly, hw in ((-22.0, 11.0), (-14.0, 7.5)):
            d = min(d, sd_box(u, v, 0.0, ly, hw, 1.3))
        return d

    st = Forge()
    st.shape(stone, (20, 18, 108, 118), bevel=3.2, top=1.8, bump=lambda x, y: 0.35 * n.fbm(x / 3 + 2, y / 3, 3)
             - 1.2 * smoothstep(0.7, -0.3, carve(x, y)))
    st.build(s, s)
    st.draw(img, TOMB, shade=0.6, offset=(1.5, 2.0), blur=1.2, spec=0.1, gloss=14, gain=1.15,
            tone=lambda x, y: 0.1 * n.fbm(x / 6 + 8, y / 6, 3) - 0.03)
    # Moss creeping up from the earth and in patches, a green light of the plague at the foot.
    for y in range(s):
        for x in range(s):
            i = y * s + x
            if img.a[i] <= 0:
                continue
            u, v = loc(x + 0.5, y + 0.5)
            if v > 4:
                continue
            m = smoothstep(0.1, 0.6, n.fbm(x / 7.0, y / 5.0, 2)) * smoothstep(-34.0, -4.0, v) * 0.7
            m += 0.55 * smoothstep(0.55, 0.8, n.fbm(x / 9.0 + 20, y / 9.0, 2))
            lm = lum((img.r[i], img.g[i], img.b[i]))
            img.lighten(i, (lm * 0.7, lm * 1.6, lm * 0.55), 0.55 * clamp(m))
    # Dead grass in front.
    gr = Forge()
    rg = random.Random(21502)
    for k in range(11):
        bx = rg.uniform(22, 104)
        h_ = rg.uniform(7, 15)
        lean = rg.uniform(-5, 5)
        gr.bar(bezier((bx, 118.0), (bx + lean * 0.3, 118 - h_ * 0.5), (bx + lean * 0.8, 118 - h_ * 0.8),
                      (bx + lean, 118 - h_), 8), 0.9, 0.2, 0.0)
    gr.build(s, s)
    gr.draw(img, [(0.0, (0.03, 0.025, 0.012)), (0.5, (0.2, 0.17, 0.08)), (1.0, (0.5, 0.45, 0.22))], shade=0.4,
            offset=(0.6, 0.8), blur=0.5, spec=0.0, gloss=10, tone=lambda x, y: 0.05)
    return img.save("tombstone.png")


# --- Petal ----------------------------------------------------------------------------------------------------------
# A dead rose petal (the throne room's floor is "littered with dead rose petals"), 32 x 32, in its own colours: a curled
# teardrop gone dark crimson and brown at the edges, veined, a fold across it, lit from the top left.

def petal():
    s = 32
    img = Image(s, s)
    p = (bezier((6.0, 27.0), (1.5, 17.0), (8.0, 3.0), (17.0, 3.0), 12)
         + bezier((17.0, 3.0), (27.0, 3.0), (30.5, 14.0), (24.0, 22.0), 12)[1:]
         + bezier((24.0, 22.0), (20.0, 27.0), (12.0, 30.0), (6.0, 27.0), 12)[1:-1])
    sdf, box = poly(p)
    n = Noise(21601, 8, 8)
    veins = [[(7.5, 25.5), (11.0, 17.0), (15.0, 9.0)], [(8.0, 25.0), (15.0, 18.0), (23.0, 13.0)],
             [(8.0, 26.0), (14.0, 24.0), (21.0, 21.5)]]

    def bump(x, y):
        d = min(min(sd_segment(x, y, *v[i], *v[i + 1]) for i in range(2)) for v in veins)
        b = 0.45 * n.fbm(x / 4, y / 4, 2) - 0.5 * smoothstep(1.3, 0.2, d)
        # A fold across the petal, a ridge between its top and its tip.
        b += 0.9 * math.exp(-((x * 0.7 + y * 0.7 - 24.0) / 1.6) ** 2)
        return b

    f = Forge()
    f.shape(sdf, box, bevel=3.2, top=1.5, bump=bump)
    f.build(s, s)
    f.draw(img, PETAL, shade=0.5, offset=(0.8, 1.1), blur=0.7, spec=0.18, gloss=14, gain=1.2,
           tone=lambda x, y: 0.1 * n.fbm(x / 3 + 1, y / 3, 2) - 0.14 * smoothstep(5.0, 0.0, -sdf(x, y)))
    # Dried to brown along the edge.
    for y in range(s):
        for x in range(s):
            i = y * s + x
            if img.a[i] > 0:
                d = -sdf(x + 0.5, y + 0.5)
                img.lighten(i, (0.22, 0.1, 0.06), 0.5 * smoothstep(3.0, 0.0, d))
    return img.save("petal.png")


# --- Small lights ---------------------------------------------------------------------------------------------------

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


def ember():
    s = 32
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 16, y + 0.5 - 16)
            a = cover(d - 1.6, 0.9) + 0.55 * math.exp(-(d / 3.4) ** 2) + 0.22 * math.exp(-(d / 7.5) ** 2)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(12.5, 15.0, d))
    return img.save("ember.png")


# --- Controls -------------------------------------------------------------------------------------------------------

def plate(material, outer, w=128, h=32, bevel=2.2, tone=None, rim=None, rim_w=1.6, glow=0.0, glow_col=GREEN,
          dark_bevel=0.35, spec=0.3, halo=2.4):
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
                img.lighten(i, mix(glow_col, (1, 1, 1), 0.45), glow * 0.85 * cover(e - 0.35, 0.6))
    if rim:
        b = Metal()
        b.shape(lambda x, y: max(outer(x, y), -(outer(x, y) + rim_w)), (0, 0, w, h), bevel=0.8, top=0.8, z=0.3)
        b.build(w, h)
        b.draw(img, rim, shade=0.35, offset=(0.5, 0.8), blur=0.6, spec=0.6, gloss=22)
    return img


# The tab: a slab of dark stone, its left end a pointed arch (a point at the middle of the end), its right end square.
TAB_PTS = (bezier((1.0, 16.0), (3.5, 8.0), (9.0, 2.5), (17.0, 1.0), 12) + [(127.0, 1.0), (127.0, 31.0), (17.0, 31.0)]
           + bezier((17.0, 31.0), (9.0, 29.5), (3.5, 24.0), (1.0, 16.0), 12)[1:-1])
TAB_OUTER = poly(TAB_PTS)[0]


def tabs():
    gr = Noise(21701, 32, 8)
    for name, rim, rim_w, glow, lift in (("tab.png", BRONZE, 1.0, 0.0, -0.05), ("tab_selected.png", BRONZE, 1.6, 0.5, 0.0)):
        def tone(x, y, lift=lift):
            return lift + 0.05 * gr.fbm(x / 8, y / 8, 2) - 0.06 * (y - 16) / 16

        img = plate(CUT, TAB_OUTER, tone=tone, rim=rim, rim_w=rim_w, glow=glow, glow_col=GREEN, bevel=2.2, halo=1.8)
        img.save(name)


BUTTON_OUTER = convex_sdf([(0.5, 8.0), (8.0, 0.5), (120.0, 0.5), (127.5, 8.0), (127.5, 24.0), (120.0, 31.5),
                           (8.0, 31.5), (0.5, 24.0)])[0]


def buttons():
    def rows(y):
        # Two facets meeting a little above the middle: the upper one catching the light. Same in every column.
        return -0.1 * (y - 16) / 16 + 0.05 * smoothstep(13.0, 12.0, y)

    for name, material, lift, rim, rim_w, line in (("button.png", CUT, 0.0, BRONZE, 2.4, 0.55),
                                                   ("button_plain.png", STONE, 0.05, IRONC, 1.6, 0.0),
                                                   ("button_danger.png", RUST, -0.12, BRONZE, 1.6, 0.0)):
        img = plate(material, BUTTON_OUTER, tone=lambda x, y, lift=lift: rows(y) + lift, rim=rim, rim_w=rim_w,
                    dark_bevel=0.4, glow=line, glow_col=GREEN, halo=1.4)
        g = Metal()
        for cx in (6.2, 121.8):
            g.dome(cx, 16.0, 2.4, 1.0)
        g.build(128, 32)
        g.draw(img, BRONZE if rim is BRONZE else IRONC, shade=0.45, offset=(0.4, 0.6), blur=0.5, spec=0.7, gloss=26)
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
    n1, n2 = Noise(21801, 16, 4), Noise(21802, 32, 8)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            depth = 5.0 + 4.0 * n1.fbm(X / 4, 0.5, 2)
            a = clamp(1 - Y / depth) ** 1.4 * (0.8 + 0.2 * n2.fbm(X / 2, Y / 2, 2))
            a += 0.25 * math.exp(-(Y / (depth * 1.4)) ** 2)
            img.a[y * w + x] = clamp(a) * (1 - smoothstep(10.0, 15.5, Y))
    return img.save("edge.png")



# --- Engine art -----------------------------------------------------------------------------------------------------
# The grave engine's art (themes/next/Grave.lua). Light (mist, wisp, dust) is white, its shape in the alpha; the rest is
# in its own colours.

# The ground, 256 x 32, tiled across: dark grave earth, its top edge ragged (clear above it), pebbles and a few roots in
# it, a creep of green lichen along the edge, darker as it goes down. Opaque to the bottom row.

def ground():
    w, h = 256, 32
    img = Image(w, h)
    top_n, grain, lich = Noise(22001, 16, 1), Noise(22002, 64, 8), Noise(22003, 32, 2)
    cells = Cells(22004, 256, 16, 0.9)

    def top_y(x):
        return 7.5 + 3.2 * top_n.fbm(x / 16.0, 0.5, 3) + 1.0 * grain.at(x / 2.0, 0.5)

    roots = Lines(3.0)
    rr = random.Random(22005)
    for _ in range(5):
        x = rr.uniform(20, 230)
        y = rr.uniform(14, 24)
        pts = [(x, y)]
        for _ in range(6):
            x += rr.uniform(6, 12)
            y = clamp(y + rr.uniform(-4, 4), 11, 29)
            pts.append((x, y))
        roots.add(pts)
    roots.build(w, h)

    def bump(x, y):
        v = 0.7 * grain.fbm(x / 4, y / 4, 3)
        e, cid, (px, py) = cells.near(x, y)
        if cid % 4 == 0:
            r = 3.0 + (cid % 7) * 0.45
            d = math.hypot(x - px, y - py)
            if d < r:
                v += 1.8 * math.sqrt(1 - (d / r) ** 2)
        v -= 0.9 * smoothstep(1.6, 0.3, roots.dist(x, y))
        return v

    def sdf(x, y):
        return top_y(x) - y

    f = Forge()
    f.shape(lambda x, y: max(sdf(x, y), y - 40.0), (-2, 0, 258, 34), bevel=2.0, top=1.4, bump=bump)
    f.build(w, h)
    f.draw(img, EARTH, shade=0, spec=0.05, gloss=10, gain=1.2,
           tone=lambda x, y: 0.1 * grain.fbm(x / 6 + 5, y / 6, 3) - 0.22 * clamp((y - top_y(x)) / 24.0))
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if img.a[i] > 0:
                d = y + 0.5 - top_y(x + 0.5)
                m = smoothstep(0.0, 0.55, lich.fbm(x / 9.0, y / 5.0, 2) + 0.2) * smoothstep(5.0, 0.5, d)
                lm = lum((img.r[i], img.g[i], img.b[i]))
                img.lighten(i, (lm * 0.5, lm * 1.5, lm * 0.35), 0.6 * m)
    return img.save("ground.png")


# A puff of mist, 128 x 128, white: a dozen soft blobs heaped into a billowing cloud, its edge torn by noise, clear at the
# file's edge.

def mist():
    s = 128
    img = white(s, s)
    rng = random.Random(22101)
    blobs = []
    for _ in range(16):
        a, d = rng.uniform(0, TAU), rng.uniform(0, 30)
        blobs.append((64 + d * math.cos(a) * 1.15, 64 + d * math.sin(a) * 0.85, rng.uniform(14, 26)))
    n = Noise(22102, 16, 16)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            v = sum(math.exp(-(math.hypot(X - bx, Y - by) / r) ** 2) for bx, by, r in blobs) / 5.0
            v *= 0.7 + 0.5 * n.fbm(X / 9, Y / 9, 3)
            d = math.hypot(X - 64, Y - 64)
            img.a[y * s + x] = clamp(v) * 0.85 * (1 - smoothstep(46.0, 61.0, d))
    return img.save("mist.png")


# A ghostly wisp, 64 x 128, white: a soft head near the top with a tail that curls down and away, thinning to nothing,
# a hooked second strand, clear at the file's edge.

def wisp():
    w, h = 64, 128
    img = white(w, h)
    tail = (bezier((46.0, 124.0), (10.0, 108.0), (58.0, 78.0), (28.0, 52.0), 20)
            + bezier((28.0, 52.0), (14.0, 38.0), (24.0, 22.0), (34.0, 24.0), 12)[1:])
    hook = bezier((30.0, 60.0), (50.0, 54.0), (54.0, 38.0), (42.0, 34.0), 16)
    n = Noise(22201, 8, 16)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            d, t = polyline_dt(tail, X, Y)
            wd = 1.2 + 5.5 * math.sin(math.pi * clamp(t * 0.95)) ** 0.8 + 3.0 * smoothstep(0.7, 1.0, t)
            a = math.exp(-(d / wd) ** 2)
            d2, t2 = polyline_dt(hook, X, Y)
            a = max(a, 0.55 * math.exp(-(d2 / (3.4 * math.sin(math.pi * clamp(t2)) ** 0.7 + 0.5)) ** 2))
            dh = math.hypot(X - 33.0, Y - 22.0)
            a = max(a, 0.9 * math.exp(-(dh / 8.5) ** 2))
            a *= 0.75 + 0.35 * n.fbm(X / 5, Y / 9, 2)
            a *= 1 - 0.55 * smoothstep(0.0, 0.2, t) * 0 - 0.5 * (1 - t) ** 3
            fade = smoothstep(0, 6, min(X, w - X, Y, h - Y))
            img.a[y * w + x] = clamp(a) * 0.9 * fade
    return img.save("wisp.png")


# A clod of grave earth, 32 x 32, in its own colours: a lumpy round of dark earth with a pale pebble in it.

def soil():
    s = 32
    img = Image(s, s)
    n = Noise(22301, 8, 8)
    rr = random.Random(22302)
    ph = [rr.uniform(0, TAU) for _ in range(3)]

    def rad(a):
        return 10.2 + 1.6 * math.sin(2 * a + ph[0]) + 1.1 * math.sin(3 * a + ph[1]) + 0.7 * math.sin(5 * a + ph[2])

    f = Forge()
    f.shape(lambda x, y: math.hypot(x - 16.0, y - 16.5) - rad(math.atan2(y - 16.5, x - 16.0)), (4, 4, 28, 29),
            bevel=4.0, top=2.2, bump=lambda x, y: 0.8 * n.fbm(x / 2.2, y / 2.2, 3))
    f.dome(12.0, 13.0, 2.0, 2.2)
    f.dome(20.5, 19.0, 1.5, 2.0)
    f.build(s, s)
    f.draw(img, EARTH, shade=0.45, offset=(0.8, 1.1), blur=0.7, spec=0.08, gloss=10, gain=1.25,
           tone=lambda x, y: 0.12 * n.fbm(x / 3 + 2, y / 3, 3))
    return img.save("soil.png")


# Bones, 256 x 64: four 64 x 64 frames side by side, in ivory and their own colours, lit from the top left: a skull (its
# sockets dark), a femur on the diagonal, a curved rib, a jawbone with its teeth.

def bones():
    w, h = 256, 64
    img = Image(w, h)
    n = Noise(22401, 32, 8)
    draw_skull(img, 32.0, 29.0, 40.0, seed=22402, eyes=False, shade=0.5)
    for ex, ey in skull_sdfs(32.0, 29.0, 40.0)[2]:
        for y in range(int(ey - 6), int(ey + 7)):
            for x in range(int(ex - 6), int(ex + 7)):
                d = sd_ellipse(x + 0.5, y + 0.5, ex, ey, 0.092 * 40, 0.088 * 40)
                if d < 0.6:
                    img.over(y * w + x, (0.045, 0.03, 0.025), cover(d, 0.9))
    f = Forge()
    # The femur: a shaft on the diagonal, a ball and a pair of knuckles at its ends.
    a, b = (76.0, 50.0), (114.0, 16.0)
    f.bar([a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2), b], 3.3, 3.3, 0.5)
    dx, dy = b[0] - a[0], b[1] - a[1]
    ln = math.hypot(dx, dy)
    ux, uy, px_, py_ = dx / ln, dy / ln, -dy / ln, dx / ln
    f.dome(b[0] - ux * 2 + px_ * 5.0, b[1] - uy * 2 + py_ * 5.0, 5.4, 0.2)
    f.dome(b[0] - ux * 5 - px_ * 1.5, b[1] - uy * 5 - py_ * 1.5, 4.6, 0.2)
    f.dome(a[0] + ux * 2 + px_ * 3.6, a[1] + uy * 2 + py_ * 3.6, 4.4, 0.2)
    f.dome(a[0] + ux * 2 - px_ * 3.6, a[1] + uy * 2 - py_ * 3.6, 4.4, 0.2)
    # The rib: a long curve, thick at the knob, thinning to its tip.
    rib = bezier((144.0, 52.0), (136.0, 26.0), (160.0, 11.0), (182.0, 21.0), 24)
    f.bar(rib, 3.4, 1.4, 0.3)
    f.dome(144.0, 52.0, 4.4, 0.3)
    # The jaw: two rising rami joined by a curve, a row of teeth along it.
    jaw = (bezier((204.0, 14.0), (204.0, 42.0), (210.0, 53.0), (226.0, 54.0), 14)
           + bezier((226.0, 54.0), (242.0, 53.0), (248.0, 42.0), (248.0, 14.0), 14)[1:])
    f.bar(jaw, 3.6, 3.0, 0.3)
    f.dome(204.0, 13.0, 3.6, 0.4)
    f.dome(248.0, 13.0, 3.6, 0.4)
    for k in range(1, 8):
        i = int(len(jaw) * (0.16 + 0.68 * (k - 1) / 6))
        tx, ty = jaw[i]
        f.dome(tx + (226.0 - tx) * 0.1, ty + (44.0 - ty) * 0.12, 1.5, 0.9)
    f.build(w, h)
    f.draw(img, BONE, shade=0.5, offset=(0.8, 1.2), blur=0.8, spec=0.3, gloss=18, gain=1.1,
           tone=lambda x, y: 0.07 * n.fbm(x / 5, y / 5, 3))
    return img.save("bones.png")


# A decay stain, 128 x 128, in its own colours: a blotch of rot that grows over the stone as the bag rots away. Sickly
# green-brown mottling with darker brown pits (a few eaten through), yellow-green mould along its ragged edge, a few dark
# veins; the alpha an irregular blotch, soft and ragged at its edge, clear at the file's corners. Lit from the top left.

ROT = [(0.0, (0.05, 0.03, 0.015)), (0.3, (0.13, 0.1, 0.04)), (0.55, (0.26, 0.24, 0.08)), (0.8, (0.4, 0.42, 0.13)),
       (1.0, (0.58, 0.62, 0.22))]


def rot():
    s = 128
    img = Image(s, s)
    n1, n2, n3 = Noise(22601, 16, 16), Noise(22602, 32, 32), Noise(22603, 32, 32)
    veins = Lines(3.0)
    rv = random.Random(22604)
    for _ in range(5):
        a = rv.uniform(0, TAU)
        x, y = 64 + 8 * math.cos(a), 64 + 8 * math.sin(a)
        pts = [(x, y)]
        for _ in range(7):
            a += rv.uniform(-0.7, 0.7)
            x, y = x + 7 * math.cos(a), y + 7 * math.sin(a)
            pts.append((x, y))
        veins.add(pts)
    veins.build(s, s)
    H = [0.0] * (s * s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            H[y * s + x] = n2.fbm(X / 6, Y / 6, 3) + 0.6 * n3.fbm(X / 3, Y / 3, 2)
    for y in range(1, s - 1):
        for x in range(1, s - 1):
            X, Y = x + 0.5, y + 0.5
            d = math.hypot(X - 64, Y - 64)
            v = 1 - d / 56.0 + 0.55 * n1.fbm(X / 14, Y / 14, 3)
            a = smoothstep(0.02, 0.3, v) * (1 - smoothstep(50.0, 60.0, d))
            pit = smoothstep(0.55, 0.8, n3.fbm(X / 7 + 5, Y / 7, 2))
            a *= 1 - 0.85 * smoothstep(0.78, 0.92, n3.fbm(X / 7 + 5, Y / 7, 2))
            if a <= 0.01:
                continue
            gx = (H[y * s + x + 1] - H[y * s + x - 1]) * 0.5
            gy = (H[(y + 1) * s + x] - H[(y - 1) * s + x]) * 0.5
            nrm = norm3(-gx * 0.8, -gy * 0.8, 1.0)
            t = 0.5 + (dot_l(nrm) - LIGHT[2]) * 0.9 + 0.12 * n1.fbm(X / 9 + 3, Y / 9, 2) - 0.3 * pit
            col = ramp(ROT, t)
            edge = 1 - smoothstep(0.02, 0.4, v)
            col = mix(col, (0.55, 0.62, 0.18), 0.55 * edge)
            vd = veins.dist(X, Y)
            col = mix(col, (0.03, 0.02, 0.01), 0.7 * smoothstep(1.6, 0.4, vd))
            img.over(y * s + x, col, clamp(a))
    return img.save("rot.png")


def dust():
    s = 64
    img = white(s, s)
    rng = random.Random(22501)
    blobs = [(32 + rng.uniform(-9, 9), 33 + rng.uniform(-6, 6), rng.uniform(8, 12)) for _ in range(6)]
    n = Noise(22502, 16, 16)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            v = sum(math.exp(-(math.hypot(X - bx, Y - by) / r) ** 2) for bx, by, r in blobs) / 2.2
            v *= 0.75 + 0.35 * n.fbm(X / 4, Y / 4, 3)
            d = math.hypot(X - 32, Y - 32)
            img.a[y * s + x] = clamp(v) * 0.9 * (1 - smoothstep(24.0, 30.5, d))
    return img.save("dust.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "frame.png": (64, 256), "frame_outer.png": (64, 256), "top.png": (256, 64),
         "base.png": (256, 32), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64), "corner_bl.png": (64, 64),
         "corner_br.png": (64, 64), "crest.png": (128, 128), "glow.png": (128, 128), "cauldron.png": (128, 128),
         "brew.png": (128, 128), "lantern.png": (128, 128), "tombstone.png": (128, 128), "petal.png": (32, 32),
         "ember.png": (32, 32), "mote.png": (32, 32), "glint.png": (32, 32), "tab.png": (128, 32),
         "tab_selected.png": (128, 32), "button.png": (128, 32), "button_plain.png": (128, 32),
         "button_danger.png": (128, 32), "edge.png": (64, 16), "line.png": (64, 16), "ground.png": (256, 32),
         "mist.png": (128, 128), "wisp.png": (64, 128), "soil.png": (32, 32), "bones.png": (256, 64),
         "dust.png": (64, 64), "rot.png": (128, 128)}

WHITE = ["glow.png", "ember.png", "mote.png", "glint.png", "edge.png", "line.png", "mist.png", "wisp.png", "dust.png"]


def check_white(name):
    w, h, px = read_rgba(name)
    worst = max(255 - min(p[0], p[1], p[2]) for p in px)
    ok = worst == 0
    print("  white %-16s darkest channel %d below white%s" % (name, worst, "" if ok else "  <-- FAILS"))
    return ok


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("frame.png", (False,)), ("frame_outer.png", (False,)),
                       ("top.png", (True,)), ("base.png", (True,)), ("line.png", (True,)), ("edge.png", (True,)),
                       ("ground.png", (True,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "glow.png", "cauldron.png", "brew.png", "tombstone.png", "petal.png", "mote.png",
                 "glint.png", "ember.png", "corner_tl.png", "corner_tr.png", "corner_bl.png", "corner_br.png",
                 "mist.png", "wisp.png", "soil.png", "bones.png", "dust.png", "rot.png"):
        ok &= check_edges(name)
    for name, sides in (("top.png", ("left", "right")), ("base.png", ("left", "right")),
                        ("frame.png", ("top", "bottom")), ("frame_outer.png", ("top", "bottom")),
                        ("lantern.png", ("top",)), ("line.png", ("left", "right")),
                        ("edge.png", ("left", "right", "top"))):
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
    good = lu < 0.16 and cov > 0.99 and all(abs(col[c] - BODY_MEAN[c]) < 0.01 for c in range(3))
    print("  body.png  mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
        col[0], col[1], col[2], lu, cov, "" if good else "  <-- FAILS"))
    ok &= good
    for name in ("tab.png", "tab_selected.png", "button_plain.png", "button.png", "button_danger.png"):
        col, lu, cov = stats(name)
        good = lu < 0.32 and cov > 0.85
        print("  plate %-17s mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
            name, col[0], col[1], col[2], lu, cov, "" if good else "  <-- FAILS"))
        ok &= good
    # The ground: clear at its top, opaque along its bottom row; the bones: each of the four frames holds something and
    # nothing crosses into the next.
    w, h, px = read_rgba("ground.png")
    good = min(px[(h - 1) * w + x][3] for x in range(w)) == 255 and max(px[x][3] for x in range(w)) == 0
    print("  ground.png top row clear, bottom row opaque%s" % ("" if good else "  <-- FAILS"))
    ok &= good
    w, h, px = read_rgba("bones.png")
    for k in range(4):
        x0 = 64 * k
        have = sum(px[y * w + x][3] for y in range(h) for x in range(x0 + 2, x0 + 62)) / 255
        edge_ = max(px[y * w + x][3] for y in range(h) for x in (x0, x0 + 63))
        good = have > 150 and edge_ < 10
        print("  bones.png frame %d: %d px drawn, edge alpha %d%s" % (k, have, edge_, "" if good else "  <-- FAILS"))
        ok &= good
    return ok


PREVIEWS = ["crest.png", "cauldron.png", "lantern.png", "tombstone.png", "bones.png", "corner_tl.png"]

MAKERS = [body, frame, top, base, corners, crest, glow, cauldron, brew, lantern, tombstone, petal, mote, glint, ember,
          tabs, buttons, line, edge, ground, mist, wisp, soil, bones, dust, rot]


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
