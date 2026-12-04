#!/usr/bin/env python3
# Makes the Races - Dark Iron Dwarf theme's art (a BetterBags Next theme): Shadowforge City, deep within Blackrock
# Mountain above the Molten Core; black iron smelted at the black forge, lava-lined depths, "upon hammer and anvil, our
# kingdom was forged". Black iron with molten orange seams; angular dwarven stepped (ziggurat) geometry; glowing rune
# slots. Faintly hammered black iron plate for the body, with a few hairline cooling cracks glowing dimly deep inside;
# a slim black iron rail of two bevelled riveted flanges with an open channel between them (a lava stream scrolls under
# it); a black iron lintel along the top, its lower edge stepped like a ziggurat, an ember rune slot every 64; a band of
# crusted slag along the bottom with molten orange glowing through its cracks; the theme's own emblem (an anvil, a
# hammer across it, a flame rising behind it, in a stepped iron hexagon edged with ember); an anvil on a stepped forge
# brazier with glowing coals; iron L-brackets for each corner with an ember rivet at the elbow; iron tabs (the chosen
# one heated) and buttons (plain iron, heated, crimson-hot). Molten art: a greyscale lava flow (tinted through a ramp),
# cracked obsidian crust with the matching crack glow, a lava channel in its own colours, and light (glow, ember,
# steam, lip, heat, rim, drip, pool, fire, lavafall) white, its shape in the alpha, so the theme tints it. Everything is lit
# from the top left: iron is drawn as one height field of round bars, bevelled shapes and domes, its coverage
# supersampled 4 x 4 at its edges, and shaded. Every random source is seeded: runs are byte-identical. Standard library
# only. Run from the addon's root:
#   python3 tools/next_darkiron.py              (everything, then the checks)
#   python3 tools/next_darkiron.py body crest   (only those)
#   python3 tools/next_darkiron.py preview      (ASCII previews of the shapes, from the files written)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "DarkIron")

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


# --- Iron -----------------------------------------------------------------------------------------------------------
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


class Iron:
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
        """(signed distance to the iron, its height) at (x, y)."""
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
        material = material or IRON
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
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55.

BODY_MEAN = (0.08, 0.065, 0.06)
# Black iron, a warm cast: flat about 0.09, lit edges to a warm grey.
IRON = [(0.0, (0.008, 0.006, 0.006)), (0.3, (0.035, 0.028, 0.026)), (0.55, (0.095, 0.078, 0.07)),
        (0.8, (0.23, 0.19, 0.17)), (1.0, (0.55, 0.47, 0.41))]
# Iron in the heat: a dull red-brown, glowing at its highlights.
IRON_HOT = [(0.0, (0.03, 0.008, 0.004)), (0.3, (0.09, 0.03, 0.014)), (0.55, (0.17, 0.065, 0.03)),
            (0.8, (0.40, 0.17, 0.06)), (1.0, (0.95, 0.62, 0.30))]
IRON_WARM = [(0.0, (0.02, 0.009, 0.006)), (0.3, (0.06, 0.03, 0.018)), (0.55, (0.13, 0.065, 0.035)),
             (0.8, (0.32, 0.16, 0.07)), (1.0, (0.85, 0.55, 0.30))]
IRON_RED = [(0.0, (0.025, 0.005, 0.004)), (0.3, (0.07, 0.015, 0.01)), (0.55, (0.14, 0.03, 0.02)),
            (0.8, (0.33, 0.07, 0.04)), (1.0, (0.85, 0.40, 0.28))]
# Coals and molten metal: dark red through ember to white hot.
HEAT = [(0.0, (0.12, 0.015, 0.008)), (0.3, (0.6, 0.08, 0.03)), (0.6, (1.0, 0.45, 0.1)), (0.85, (1.0, 0.8, 0.35)),
        (1.0, (1.0, 0.97, 0.85))]
EMBER = (1.0, 0.45, 0.1)
MOLTEN = (1.0, 0.8, 0.35)
DEEP_RED = (0.6, 0.08, 0.03)
WHITE_HOT = (1.0, 0.96, 0.85)
OBSIDIAN = (0.022, 0.019, 0.03)
SHEEN = (0.30, 0.27, 0.48)
SHADE = (0.01, 0.006, 0.005)


def hot_dome(img, cx, cy, r, glow=0.5, ramp_=None):
    """A glowing rivet: a dome shaded from deep red to white hot by its light, in a soft ember glow."""
    ramp_ = ramp_ or HEAT
    glow_at(img, cx, cy, r * 1.1, glow, EMBER, cut=r * 3.0)
    for y in range(max(0, int(cy - r - 2)), min(img.h, int(cy + r + 2) + 1)):
        for x in range(max(0, int(cx - r - 2)), min(img.w, int(cx + r + 2) + 1)):
            n, col = 0, [0.0, 0.0, 0.0]
            for j in range(4):
                for i in range(4):
                    px, py = x + (i + 0.5) / 4 - cx, y + (j + 0.5) / 4 - cy
                    q = (px * px + py * py) / (r * r)
                    if q < 1:
                        n += 1
            if not n:
                continue
            px, py = x + 0.5 - cx, y + 0.5 - cy
            q = min(0.999, (px * px + py * py) / (r * r))
            nz = math.sqrt(1 - q)
            nx, ny = px / r, py / r
            diff = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
            c = ramp(ramp_, 0.45 + 0.55 * diff)
            hv = max(0.0, nx * HALF[0] + ny * HALF[1] + nz * HALF[2])
            s = 0.6 * hv ** 30
            img.over(y * img.w + x, (min(1, c[0] + s), min(1, c[1] + s), min(1, c[2] + s)), n / 16.0)


# --- Resting art ----------------------------------------------------------------------------------------------------

# The body, 256 x 256, opaque, tiled both ways: black iron plate, faintly hammered (shallow soft dimples, one round
# each jittered point of a 7 x 7 grid, lit from the top left), a warm tone wandering across it, a fine grain; a few
# hairline cooling cracks (a darker line, a very dim ember deep in it). Every noise repeats over 256 and every crack has
# copies a tile either way, so it tiles exactly. The ground is rescaled so the whole averages BODY_MEAN.
def body_cracks():
    rng = random.Random(1201)
    cracks = []
    for start in ((40, 70), (170, 30), (120, 180), (220, 150)):
        x, y = start
        ang = rng.uniform(0, TAU)
        pts = [(x, y)]
        main = []
        for k in range(rng.randint(9, 13)):
            ang += rng.uniform(-0.6, 0.6)
            step = rng.uniform(4.0, 7.0)
            x, y = x + step * math.cos(ang), y + step * math.sin(ang)
            pts.append((x, y))
            if k in (3, 7):
                main.append((x, y, ang))
        cracks.append(pts)
        for bx, by, ba in main:
            a2 = ba + rng.choice((-1, 1)) * rng.uniform(0.7, 1.1)
            br = [(bx, by)]
            for _ in range(rng.randint(2, 4)):
                a2 += rng.uniform(-0.5, 0.5)
                bx, by = bx + 4.5 * math.cos(a2), by + 4.5 * math.sin(a2)
                br.append((bx, by))
            cracks.append(br)
    return cracks


def body():
    s = 256
    n = s * s
    rng = random.Random(1101)
    G = 7
    cell = s / G
    dimples = []
    for j in range(G):
        for i in range(G):
            dimples.append(((i + 0.5 + rng.uniform(-0.35, 0.35)) * cell, (j + 0.5 + rng.uniform(-0.35, 0.35)) * cell,
                            rng.uniform(13.0, 21.0), rng.uniform(0.8, 1.3)))
    # Dimples a tile either way, bucketed by the grid cell their middle is in.
    tiled = [(dx + ox, dy + oy, R, dep) for dx, dy, R, dep in dimples for ox in (-s, 0, s) for oy in (-s, 0, s)]
    H = [0.0] * n
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            hh = 0.0
            for dx, dy, R, dep in tiled:
                if abs(dx - X) > R or abs(dy - Y) > R:
                    continue
                q = ((dx - X) ** 2 + (dy - Y) ** 2) / (R * R)
                if q < 1:
                    hh -= dep * (1 - q) ** 2
            H[y * s + x] = hh * 3.0
    tone = Noise(1102, 4, 4)
    tone2 = Noise(1103, 8, 8)
    grain = Noise(1104, 64, 64)
    lines = Lines(margin=6)
    for pl in body_cracks():
        lines.add_tiled(pl, s, s)
    lines.build(s, s)
    base = [None] * n
    ca = [0.0] * n
    cc = [None] * n
    for y in range(s):
        for x in range(s):
            i = y * s + x
            gx = (H[y * s + (x + 1) % s] - H[y * s + (x - 1) % s]) * 0.5
            gy = (H[((y + 1) % s) * s + x] - H[((y - 1) % s) * s + x]) * 0.5
            nx, ny = -gx, -gy
            ln = math.sqrt(nx * nx + ny * ny + 1.0)
            diff = (nx * LIGHT[0] + ny * LIGHT[1] + LIGHT[2]) / ln
            t = 0.5 + 0.5 * tone.fbm(x / 64, y / 64, 3)
            t = clamp(0.5 + 0.8 * (t - 0.5) + 0.15 * tone2.fbm(x / 32 + 3, y / 32 + 1, 2))
            col = mix((0.085, 0.07, 0.066), (0.12, 0.097, 0.085), t)
            k = (1 + (diff - LIGHT[2]) * 1.3) * (1 + 0.05 * grain.fbm(x / 4, y / 4, 2))
            hv = max(0.0, (nx * HALF[0] + ny * HALF[1] + HALF[2]) / ln)
            sp = 0.025 * hv ** 40
            base[i] = (col[0] * k + sp, col[1] * k + sp * 0.9, col[2] * k + sp * 0.8)
            d = lines.dist(x + 0.5, y + 0.5)
            dark = 0.6 * cover(d - 0.35, 0.8)
            ember = 0.32 * cover(d - 0.15, 0.6)
            if dark > 0.003:
                a = clamp(dark + ember * 0.6)
                c = mix((0.02, 0.012, 0.01), (0.42, 0.11, 0.03), clamp(ember / max(a, 1e-6)))
                ca[i], cc[i] = a, c
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    for c in range(3):
        s1 = sum(base[i][c] * (1 - ca[i]) for i in range(n)) / n
        s2 = sum(cc[i][c] * ca[i] for i in range(n) if ca[i]) / n
        k = (BODY_MEAN[c] - s2) / s1
        chans[c][:] = [base[i][c] * k * (1 - ca[i]) + (cc[i][c] * ca[i] if ca[i] else 0.0) for i in range(n)]
    return img.save("body.png")


# The rail, 32 x 256, repeating down the bag's side (drawn 24 wide): two bevelled black iron flanges (RAIL_L and RAIL_R
# their inner edges) with a raised lip along the channel, a rivet on each every 64; the channel between them clear (a
# lava stream scrolls under it), the flanges' inner faces catching its light.
RAIL_W, RAIL_H, RAIL_L, RAIL_R = 32, 256, 11.0, 21.0


def rail():
    w, h = RAIL_W, RAIL_H
    img = Image(w, h)
    iron = Iron()
    for x0, x1 in ((0.0, RAIL_L), (RAIL_R, 32.0)):
        cx, hw = (x0 + x1) / 2, (x1 - x0) / 2
        iron.shape(lambda x, y, cx=cx, hw=hw: abs(x - cx) - hw, (x0, -8, x1, h + 8), bevel=2.2, top=1.2, z=0.0)
        lip = x1 - 1.4 if x0 < 16 else x0 + 1.4
        iron.bar([(lip, -8), (lip, h + 8)], 1.1, z=0.6)
        for k in range(4):
            iron.dome(cx - (0.7 if x0 < 16 else -0.7), 32.0 + 64 * k, 2.1, 0.9)
    # A joint across each flange every 64, between the rivets: a fine step.
    for k in range(-1, 5):
        y = 64.0 * k
        for x0, x1 in ((0.5, RAIL_L - 2.6), (RAIL_R + 2.6, 31.5)):
            iron.bar([(x0 + 1.5, y), (x1 - 1.5, y)], 0.55, z=1.0)
    iron.build(w, h)
    grain = Noise(1301, 8, 64)
    iron.draw(img, IRON, shade=0, spec=0.35, gloss=20, tone=lambda x, y: 0.04 * grain.fbm(x / 4, y / 4, 2))
    # The lava's light on the channel's walls.
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if img.a[i] <= 0:
                continue
            X = x + 0.5
            d = min(abs(X - RAIL_L), abs(X - RAIL_R))
            img.lighten(i, EMBER, 0.28 * math.exp(-(d / 1.6) ** 2))
    for y in range(h):
        for x in range(w):
            if RAIL_L <= x + 0.5 <= RAIL_R:
                img.a[y * w + x] = 0.0
    return img.save("rail.png")


# The lintel along the top, 128 x 32, repeating along (drawn 24 tall): a black iron band (rows 0 to 9) with a fine rib,
# its lower edge stepping down like an upturned ziggurat to a point at CROWN_RUNES (every 64) and a small step between;
# a rune slot glowing ember orange in each ziggurat's lowest step. Transparent below.
CROWN_RUNES = (32.0, 96.0)


def crown():
    w, h = 128, 32
    img = Image(w, h)
    iron = Iron()
    iron.shape(lambda x, y: abs(y - 3.5) - 6.0, (-8, -4, w + 8, 10), bevel=1.6, top=1.0, z=0.0)
    iron.bar([(-8, 7.0), (w + 8, 7.0)], 0.7, z=0.8)
    for cx in CROWN_RUNES:
        for k, (hw, bot) in enumerate(((23.0, 13.5), (16.0, 18.0), (9.5, 23.0))):
            def step(x, y, cx=cx, hw=hw, bot=bot):
                return max(abs(x - cx) - hw, abs(y - (bot - 8) / 2) - (bot + 8) / 2)

            iron.shape(step, (cx - hw, -4, cx + hw, bot), bevel=1.4, top=1.0, z=0.12 * (k + 1))
        mid = cx + 32
        iron.shape(lambda x, y, mid=mid: max(abs(x - mid) - 6.0, abs(y - 3.0) - 9.5),
                   (mid - 6, -4, mid + 6, 12.5), bevel=1.2, top=1.0, z=0.1)
        for sd in (-1, 1):
            iron.dome(cx + sd * 19.0, 4.0, 1.6, 1.0)
    iron.tile(px=w)
    iron.build(w, h)
    grain = Noise(1401, 32, 8)
    iron.draw(img, IRON, shade=0.55, offset=(0.9, 1.4), blur=0.9, spec=0.35, gloss=20,
              tone=lambda x, y: 0.035 * grain.fbm(x / 4, y / 4, 2))
    # The rune slots: a recess with molten light in it, a fine dwarven rune of iron across the light.
    for cx in CROWN_RUNES:
        for y in range(h):
            for x in range(w):
                X, Y = x + 0.5, y + 0.5
                d = sd_box(X, Y, cx, 16.8, 2.4, 3.6, 0.8)
                i = y * w + x
                if d < 1.2 and img.a[i] > 0:
                    img.darken(i, 0.7 * cover(d - 0.6, 1.0))
                if d < 0.5:
                    t = clamp(0.55 + 0.45 * math.exp(-((X - cx) / 1.5) ** 2) - 0.3 * clamp((d + 2.4) / 2.4))
                    img.over(i, ramp(HEAT, 0.35 + 0.65 * t), cover(d))
                    rune = min(abs(Y - 16.8 - (X - cx) * 0.9), abs(X - cx) if Y > 17.0 else 9)
                    img.darken(i, 0.55 * cover(rune - 0.35, 0.7))
        glow_at(img, cx, 16.8, 3.0, 0.22, EMBER, cut=8.0)
    return img.save("crown.png")


# The trim, 128 x 16, repeating along (drawn 10 tall): crusted slag along the bottom: dark lumpy crust (cells of a
# 128-wide tile, each domed and lit from the top left) from an uneven top edge down to the bottom row, molten orange
# glowing through the irregular cracks between the lumps, brighter and wider toward the bottom.
TRIM_PHASE = 24.0   # where along the pattern the file starts (so no crack happens to run along its wrap)


def trim():
    w, h = 128, 16
    img = Image(w, h)
    cells = Cells(1501, 128, 8, 0.9)
    edge = Noise(1502, 16, 4)
    hotn = Noise(1503, 16, 4)
    warp = Noise(1504, 16, 4)

    def top(x):
        return 4.0 + 1.6 * edge.fbm(x / 8, 0.5, 2)

    E = {}
    for y in range(-1, h + 1):
        for x in range(-1, w + 1):
            X, Y = x + 0.5 + TRIM_PHASE, y + 0.5
            wx = X + 1.5 * warp.fbm(X / 8, Y / 4, 2)
            e, cid, _ = cells.near(wx % w, Y * 1.6)
            E[(x, y)] = (e, cid)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5 + TRIM_PHASE, y + 0.5
            t = top(X)
            cov = clamp(Y - t + 0.5)
            if cov <= 0:
                continue
            e, cid = E[(x, y)]
            # Each lump a dome over its cell, slope from the edge distance's neighbours.
            def hgt(ix, iy):
                ee, cc = E[(ix, iy)]
                return 1.6 * math.sqrt(1 - (1 - clamp(ee / 3.0)) ** 2) if cc == cid else 0.0
            gx = (hgt(x + 1, y) - hgt(x - 1, y)) * 0.5
            gy = (hgt(x, y + 1) - hgt(x, y - 1)) * 0.5
            nx, ny = -gx, -gy
            ln = math.sqrt(nx * nx + ny * ny + 1.0)
            diff = (nx * LIGHT[0] + ny * LIGHT[1] + LIGHT[2]) / ln
            col = ramp(IRON, 0.5 + (diff - LIGHT[2]) * 1.2 + 0.06 * hotn.fbm(X / 4, Y / 3, 2))
            # Rim light along the crust's top edge.
            col = mix(col, (0.30, 0.25, 0.22), 0.35 * clamp(1 - (Y - t) / 1.6))
            # The glow through the cracks: width and heat wander along, more toward the bottom.
            depth = clamp((Y - t) / (h - t))
            hw = 0.3 + 0.4 * (0.5 + 0.5 * hotn.fbm(X / 8, Y / 4, 2)) + 0.35 * depth
            heat = (0.35 + 0.65 * depth) * (0.6 + 0.4 * (0.5 + 0.5 * hotn.fbm(X / 4 + 5, Y / 4, 2)))
            g = clamp(1.0 - smoothstep(hw * 0.5, hw + 0.9, e))
            if g > 0:
                hot = ramp(HEAT, 0.35 + 0.62 * heat * (0.5 + 0.5 * g))
                col = mix(col, hot, g)
            # A faint warm light on the crust beside the cracks.
            col = mix(col, EMBER, 0.12 * heat * math.exp(-(e / 2.5) ** 2))
            img.over(y * w + x, col, cov)
    return img.save("trim.png")


# The crest, 128 x 128, the theme's own emblem: a black iron anvil seen from the front (horn to the left, waist, stepped
# foot), a hammer resting diagonally across it (its head up to the right), a flame rising behind the anvil from ember to
# molten yellow; in a stepped black iron hexagon (a raised outer ring, a lower inner step) edged with an ember line,
# on a dark obsidian ground. Nothing reaches its edges.
CREST_C = (64.0, 64.0)


def hexagon(cx, cy, r):
    return [(cx + r * math.cos(math.radians(-90 + 60 * k)), cy + r * math.sin(math.radians(-90 + 60 * k)))
            for k in range(6)]


def flame(img, cx, base, tongues, noise, scale=1.0, alpha=1.0):
    """Flame tongues (x, tip, half width) rising to their tips from base: an ember edge, a molten core."""
    for y in range(img.h):
        for x in range(img.w):
            X, Y = x + 0.5, y + 0.5
            best, core = 0.0, 0.0
            for tx, tip, W in tongues:
                if Y < tip or Y > base + W:
                    continue
                u = clamp((Y - tip) / (base - tip))
                hw = W * u ** 0.6 * (1 - 0.25 * smoothstep(0.85, 1.4, (Y - tip) / (base - tip)))
                if Y > base:
                    hw *= clamp(1 - (Y - base) / W)
                dx = X - tx - (1 - u) ** 1.5 * 2.5 * scale * noise.fbm(X / (6 * scale), Y / (8 * scale), 2)
                c = clamp((hw - abs(dx)) / (1.2 * scale) + 0.5)
                if c > best:
                    best = c
                k = clamp(1 - abs(dx) / max(hw, 0.01)) * (0.35 + 0.65 * u)
                if k > core:
                    core = k
            if best > 0.003:
                img.over(y * img.w + x, ramp(HEAT, 0.42 + 0.58 * core), best * alpha)


def crest_anvil(iron, ox=0.0, oy=0.0, k=1.0):
    """An anvil from the front, its top at oy + 55.5 when k is 1 (drawn into iron)."""
    def P(pts):
        return [(ox + (x - 64) * k + 64, oy + (y - 64) * k + 64) for x, y in pts]

    top = P([(24, 58.5), (38, 55.5), (96, 55.5), (96, 64), (40, 64), (32, 62)])
    iron.shape(lambda x, y: sd_poly(x, y, top), (min(p[0] for p in top), min(p[1] for p in top),
                                                    max(p[0] for p in top), max(p[1] for p in top)),
               bevel=1.6 * k, top=1.3 * k, z=0.5 * k)
    waist = P([(46, 63), (84, 63), (77, 69), (75, 78.5), (55, 78.5), (53, 69)])
    box = (min(p[0] for p in waist), min(p[1] for p in waist), max(p[0] for p in waist), max(p[1] for p in waist))
    iron.shape(lambda x, y: sd_poly(x, y, waist), box, bevel=1.6 * k, top=1.0 * k, z=0.2 * k)
    for (x0, x1, y0, y1), z in (((47, 83, 78, 83.5), 0.25), ((41, 89, 83, 89), 0.1)):
        a, b = P([(x0, y0), (x1, y1)])
        cx, cy, hw, hh = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2, (b[0] - a[0]) / 2, (b[1] - a[1]) / 2
        iron.shape(lambda x, y, cx=cx, cy=cy, hw=hw, hh=hh: sd_box(x, y, cx, cy, hw, hh, 0.6),
                   (a[0], a[1], b[0], b[1]), bevel=1.4 * k, top=1.0 * k, z=z * k)


def crest():
    s = 128
    img = Image(s, s)
    cx, cy = CREST_C
    outer, _ = convex_sdf(hexagon(cx, cy, 61.0))
    mid, _ = convex_sdf(hexagon(cx, cy, 55.5))
    inner, _ = convex_sdf(hexagon(cx, cy, 52.0))
    # The ground: dark obsidian, a deep red warmth behind the flame.
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            c = cover(inner(X, Y) - 0.3)
            if c > 0:
                r = math.hypot(X - cx, Y - (cy - 14)) / 40.0
                col = mix(OBSIDIAN, (0.16, 0.035, 0.015), 0.8 * math.exp(-r * r * 1.5))
                img.over(y * s + x, col, c * 0.94)
    # The flame behind the anvil.
    fn = Noise(1601, 16, 16)
    flame(img, cx, 60.0, [(64.0, 13.0, 15.0), (50.0, 27.0, 9.0), (78.5, 23.0, 9.5), (40.0, 40.0, 5.5),
                          (88.0, 37.0, 5.5)], fn)
    # The frame: a raised outer ring, a lower step inside it.
    frame = Iron()
    frame.shape(lambda x, y: max(outer(x, y), -mid(x, y)), (0, 0, s, s), bevel=1.6, top=1.4, z=0.6)
    frame.shape(lambda x, y: max(mid(x, y) - 0.3, -inner(x, y)), (0, 0, s, s), bevel=1.0, top=0.8, z=0.0)
    for k in range(6):
        a = math.radians(-90 + 60 * k)
        frame.dome(cx + 58.2 * math.cos(a), cy + 58.2 * math.sin(a), 1.9, 1.6)
    frame.build(s, s)
    frame.draw(img, IRON, shade=0.5, offset=(0.8, 1.2), blur=0.9, spec=0.45, gloss=20)
    # The ember edge along the inner step.
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            d = inner(X, Y)
            g = 0.95 * math.exp(-((d + 0.6) / 0.75) ** 2)
            if g > 0.01 and d < 1.5:
                img.over(y * s + x, mix(EMBER, MOLTEN, 0.3 * g), clamp(g))
    # The anvil, then the hammer over it.
    anvil = Iron()
    crest_anvil(anvil)
    anvil.build(s, s)
    anvil.draw(img, IRON, shade=0.6, offset=(1.0, 1.5), blur=1.0, spec=0.5, gloss=20)
    # The flame's light along the anvil's top.
    for y in range(52, 70):
        for x in range(s):
            i = y * s + x
            if img.a[i] > 0.5 and abs(y + 0.5 - 56.5) < 2.5 and 26 < x < 96:
                img.lighten(i, EMBER, 0.45 * math.exp(-((y + 0.5 - 56.0) / 1.0) ** 2))
    hammer = Iron()
    ax, ay, bx, by = 40.0, 95.0, 86.0, 49.0
    L = math.hypot(bx - ax, by - ay)
    dx, dy = (bx - ax) / L, (by - ay) / L
    px, py = dy, -dx
    hammer.bar([(ax, ay), (bx, by)], 2.2, 2.6, z=0.8)
    hammer.dome(ax - dx * 1.0, ay - dy * 1.0, 2.6, 0.9)
    hx, hy = bx + dx * 2.0, by + dy * 2.0
    head = [(hx + px * 12 - dx * 5.5, hy + py * 12 - dy * 5.5), (hx + px * 13.5 - dx * 4, hy + py * 13.5 - dy * 4),
            (hx + px * 13.5 + dx * 4, hy + py * 13.5 + dy * 4), (hx + px * 12 + dx * 5.5, hy + py * 12 + dy * 5.5),
            (hx - px * 10 + dx * 5.5, hy - py * 10 + dy * 5.5), (hx - px * 10 - dx * 5.5, hy - py * 10 - dy * 5.5)]
    hammer.facets(head, bevel=1.4, top=1.1, z=1.4, ridge=0.08)
    hammer.build(s, s)
    hammer.draw(img, IRON, shade=0.6, offset=(1.0, 1.5), blur=1.0, spec=0.55, gloss=20)
    lighten_in(img, cx, 40.0, 16.0, 0.12, EMBER, cut=40)
    return img.save("crest.png")


# The anvil, 128 x 128, for the foot of the feather: an anvil on a squat stepped black iron forge brazier (three tiers,
# narrowing upward), a wide mouth in its front with glowing coals in it and their light on its jambs. Transparent round.
def anvil():
    s = 128
    img = Image(s, s)
    forge = Iron()
    for (x0, x1, y0, y1), z in (((8, 120, 110, 124), 0.0), ((16, 112, 97, 111), 0.25), ((25, 103, 86, 98), 0.5)):
        cx, cy, hw, hh = (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2, (y1 - y0) / 2
        mouth = (lambda x, y: -sd_box(x, y, 64.0, 108.0, 22.0, 9.0, 1.0))
        forge.shape(lambda x, y, cx=cx, cy=cy, hw=hw, hh=hh: max(sd_box(x, y, cx, cy, hw, hh, 0.8), mouth(x, y)),
                    (x0, y0, x1, y1), bevel=1.8, top=1.2, z=z)
    for x in (18.0, 110.0):
        forge.dome(x, 117.0, 2.2, 1.2)
    forge.build(s, s)
    # The coals first (in the mouth), the forge over them.
    coals = Cells(1701, 64, 9, 0.9)
    rng = random.Random(1703)
    glowing = [rng.random() for _ in range(81)]
    hn = Noise(1702, 16, 16)
    for y in range(95, 120):
        for x in range(40, 90):
            X, Y = x + 0.5, y + 0.5
            m = sd_box(X, Y, 64.0, 108.0, 23.0, 10.0, 1.0)
            if m > 0.5:
                continue
            e, cid, _ = coals.near(X * 1.0, Y * 1.3)
            lump = clamp(e / 2.8)
            heat = clamp(0.35 + 0.5 * (Y - 98) / 18 + 0.2 * hn.fbm(X / 5, Y / 5, 2))
            t = lerp(0.97, 0.06 + 0.6 * heat * glowing[cid], lump ** 0.5)
            col = ramp(HEAT, t)
            # Lumps lit a little from the top left.
            col = mix(col, (0.05, 0.02, 0.015), 0.35 * lump * clamp(0.5 + (Y - 104) / 10))
            img.over(y * s + x, col, cover(m))
    glow_at(img, 64.0, 104.0, 14.0, 0.3, EMBER, cut=30.0)
    forge.draw(img, IRON, shade=0.55, offset=(1.0, 1.5), blur=1.0, spec=0.4, gloss=20)
    # The coals' light on the mouth's jambs and lintel.
    for y in range(90, 124):
        for x in range(30, 100):
            i = y * s + x
            if img.a[i] <= 0:
                continue
            d = sd_box(x + 0.5, y + 0.5, 64.0, 108.0, 22.0, 9.0, 1.0)
            if 0 < d < 6:
                img.lighten(i, EMBER, 0.55 * math.exp(-(d / 2.2) ** 2))
    an = Iron()
    crest_anvil(an, 0.0, -8.0, 1.2)
    an.build(s, s)
    an.draw(img, IRON, shade=0.6, offset=(1.0, 1.5), blur=1.0, spec=0.5, gloss=20)
    return img.save("anvil.png")


# The corners, 64 x 64 each: black iron L-brackets, the arms along the two edges meeting at the corner, each arm ending
# in two steps; a bevelled plate at the elbow, a glowing ember rivet on it, an iron rivet on each arm. Drawn in corner
# space (u, v from the corner along its edges, symmetrical about the diagonal) and evaluated where each corner's pixels
# land, so each is lit from the top left.
CORNER_RIVET = 9.5


def corner_iron():
    iron = Iron()
    for horiz in (True, False):
        def box(u0, u1, v0, v1, horiz=horiz):
            cu, cv, hu, hv = (u0 + u1) / 2, (v0 + v1) / 2, (u1 - u0) / 2, (v1 - v0) / 2
            if horiz:
                return (lambda x, y: sd_box(x, y, cu, cv, hu, hv, 0.5)), (u0, v0, u1, v1)
            return (lambda x, y: sd_box(x, y, cv, cu, hv, hu, 0.5)), (v0, u0, v1, u1)

        for (u0, u1, v0, v1), z in (((1.0, 42.0, 1.0, 11.0), 0.3), ((1.0, 50.0, 1.0, 8.5), 0.15),
                                    ((1.0, 57.0, 1.0, 6.0), 0.0)):
            sdf, bb = box(u0, u1, v0, v1)
            iron.shape(sdf, bb, bevel=1.3, top=1.0, z=z)
        at = (31.0, 6.0) if horiz else (6.0, 31.0)
        iron.dome(at[0], at[1], 1.8, 1.2)
    elbow = [(1.0, 1.0), (19.0, 1.0), (19.0, 14.0), (14.0, 19.0), (1.0, 19.0)]
    sdf, bb = convex_sdf(elbow)
    iron.shape(sdf, bb, bevel=1.5, top=1.0, z=0.55)
    iron.build(64, 64)
    return iron


def corners():
    s = 64
    iron = corner_iron()
    for name, fx, fy in (("corner_tl.png", False, False), ("corner_tr.png", True, False),
                         ("corner_bl.png", False, True), ("corner_br.png", True, True)):
        img = Image(s, s)

        def mapping(x, y, fx=fx, fy=fy):
            return (s - x if fx else x), (s - y if fy else y)

        iron.draw(img, IRON, shade=0.55, offset=(1.0, 1.4), blur=0.9, spec=0.45, gloss=20, mapping=mapping)
        gx = s - CORNER_RIVET if fx else CORNER_RIVET
        gy = s - CORNER_RIVET if fy else CORNER_RIVET
        hot_dome(img, gx, gy, 3.4, glow=0.45)
        img.save(name)


# --- Controls -------------------------------------------------------------------------------------------------------

def iron_plate(name, material, outer, w=128, h=32, bevel=2.6, rim=None, rim_strength=0.0, rim_width=1.7,
               inner=None, inner_strength=0.0, rivets=(), hot_rivets=False, grain=False):
    """A plate of iron: outer(x, y) its signed distance, bevelled over bevel to a flat face, lit from the top left
    (the face a little lighter at its top); rim: a colour glowing along its edge inside, inner: a warm light over its
    face; rivets: domes. Without grain its look in a column depends only on the row where the outline is straight."""
    img = Image(w, h)
    iron = Iron()
    iron.shape(outer, (0, 0, w, h), bevel=bevel, top=1.4, z=0.0)
    if not hot_rivets:
        for x, y in rivets:
            iron.dome(x, y, 2.4, 1.0)
    iron.build(w, h)
    gn = Noise(1801, 32, 8)
    cy = h / 2

    def tone(x, y):
        t = -0.1 * (y - cy) / cy
        if grain:
            t += 0.03 * gn.fbm(x / 6, y / 3, 2)
        return t

    iron.draw(img, material, shade=0, spec=0.3, gloss=18, tone=tone)
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if img.a[i] <= 0:
                continue
            d = -outer(x + 0.5, y + 0.5)
            if rim:
                img.lighten(i, rim, rim_strength * math.exp(-(max(0.0, d - 0.4) / rim_width) ** 2))
                img.lighten(i, MOLTEN, rim_strength * 0.5 * math.exp(-(max(0.0, d - 0.3) / 0.6) ** 2))
            if inner:
                img.lighten(i, inner, inner_strength * smoothstep(1.0, 6.0, d))
            # A dark line where the bevel meets the face.
            img.darken(i, 0.25 * math.exp(-((d - bevel) / 0.6) ** 2))
    if hot_rivets:
        for x, y in rivets:
            hot_dome(img, x, y, 2.6, glow=0.35)
    return img


def tab_outer(x, y):
    # A plate with stepped corners, attached past the right edge.
    return sd_poly(x, y, [(0.5, 5.5), (2.5, 5.5), (2.5, 2.5), (5.5, 2.5), (5.5, 0.5), (150.0, 0.5), (150.0, 31.5),
                          (5.5, 31.5), (5.5, 29.5), (2.5, 29.5), (2.5, 26.5), (0.5, 26.5)])


def tabs():
    iron_plate("tab.png", IRON, tab_outer, rivets=((10.0, 16.0), (118.0, 16.0)), grain=True).save("tab.png")
    iron_plate("tab_selected.png", IRON_HOT, tab_outer, rim=EMBER, rim_strength=0.85, inner=(0.55, 0.16, 0.04),
               inner_strength=0.18, rivets=((10.0, 16.0), (118.0, 16.0)), hot_rivets=True,
               grain=True).save("tab_selected.png")


def button_outer(x, y):
    return sd_box(x, y, 64.0, 16.0, 63.5, 15.5, 4.0)


def buttons():
    iron_plate("button_plain.png", IRON, button_outer).save("button_plain.png")
    iron_plate("button.png", IRON_WARM, button_outer, rim=EMBER, rim_strength=0.8, inner=(0.45, 0.14, 0.04),
               inner_strength=0.08).save("button.png")
    iron_plate("button_danger.png", IRON_RED, button_outer, rim=(0.85, 0.10, 0.04), rim_strength=0.8,
               inner=(0.4, 0.04, 0.02), inner_strength=0.08).save("button_danger.png")


# --- Molten art -----------------------------------------------------------------------------------------------------

# Lava, 256 x 256, greyscale (tinted through a ramp), tiled both ways: two families of flow bands (sines with whole
# cycles across the tile, warped by repeating noise) swirling through each other, bright where they meet; darker crusty
# streaks dragged along the warp; values 0.45 to 1.
def lava():
    s = 256
    img = Image(s, s, (1.0, 1.0, 1.0, 1.0))
    warp = Noise(1901, 4, 4)
    warp2 = Noise(1902, 4, 4)
    crust = Noise(1903, 8, 8)
    fine = Noise(1904, 32, 32)
    for y in range(s):
        for x in range(s):
            u, v = x / s, y / s
            q = warp.fbm(x / 64, y / 64, 3)
            q2 = warp2.fbm(x / 64, y / 64, 3)
            b1 = 0.5 + 0.5 * math.sin(TAU * (2 * u + 3 * v) + 4.0 * q)
            b2 = 0.5 + 0.5 * math.sin(TAU * (3 * u - 1 * v) + 3.5 * q2 + 1.3)
            flow = 0.6 * b1 ** 2 + 0.4 * b2 ** 2
            c = crust.fbm(x / 32 + 3.0 * q, y / 32 + 3.0 * q2, 3)
            streak = smoothstep(0.1, 0.45, c)
            val = 0.3 + 0.75 * flow + 0.08 * fine.fbm(x / 8, y / 8, 2) - 0.4 * streak * (1 - flow)
            g = 0.45 + 0.55 * clamp(val)
            i = y * s + x
            img.r[i] = img.g[i] = img.b[i] = g
    return img.save("lava.png")


# The crack network shared by crust.png and cracks.png: a 6 x 6 grid of jittered points over the tile (plates 30 to 60
# across), each pixel's place warped a little by repeating noise so the cracks wander; its edge distance and plate,
# and each crack's half width (1 to 2, wandering), cached.
_CRACKS = None


def crack_field():
    global _CRACKS
    if _CRACKS is None:
        s = 256
        cells = Cells(2001, s, 6, 0.85)
        wx, wy, wn = Noise(2002, 8, 8), Noise(2003, 8, 8), Noise(2004, 16, 16)
        E, C, P, HW = [], [], [], []
        for y in range(s):
            for x in range(s):
                X, Y = x + 0.5, y + 0.5
                px = X + 3.0 * wx.fbm(X / 32, Y / 32, 2)
                py = Y + 3.0 * wy.fbm(X / 32, Y / 32, 2)
                e, cid, pt = cells.near(px, py)
                E.append(e)
                C.append(cid)
                P.append(pt)
                HW.append(1.5 + 0.5 * wn.fbm(X / 16, Y / 16, 2))
        _CRACKS = (E, C, P, HW)
    return _CRACKS


# Crust, 256 x 256, tiled both ways: cracked obsidian. Glassy near-black plates, each bevelled at its edge and tilted a
# little its own way, a faint violet-blue sheen and a glint where it faces the light (toward the top left of each);
# clear along the cracks (alpha 0 within the crack's half width, softened over a pixel).
def crust():
    s = 256
    E, C, P, HW = crack_field()
    rng = random.Random(2101)
    tilt = [(rng.uniform(-0.12, 0.12), rng.uniform(-0.12, 0.12)) for _ in range(36)]
    img = Image(s, s)
    mott = Noise(2102, 16, 16)

    def h_of(e):
        return 2.2 * math.sqrt(1 - (1 - clamp(e / 6.0)) ** 2)

    for y in range(s):
        for x in range(s):
            i = y * s + x
            e, cid, hw = E[i], C[i], HW[i]
            a = smoothstep(hw - 0.7, hw + 0.7, e)
            if a <= 0:
                continue
            gx = gy = 0.0
            nb = (y * s + (x + 1) % s, y * s + (x - 1) % s, ((y + 1) % s) * s + x, ((y - 1) % s) * s + x)
            if C[nb[0]] == cid and C[nb[1]] == cid:
                gx = (h_of(E[nb[0]]) - h_of(E[nb[1]])) * 0.5
            if C[nb[2]] == cid and C[nb[3]] == cid:
                gy = (h_of(E[nb[2]]) - h_of(E[nb[3]])) * 0.5
            gx += tilt[cid][0]
            gy += tilt[cid][1]
            nx, ny = -gx, -gy
            ln = math.sqrt(nx * nx + ny * ny + 1.0)
            nx, ny, nz = nx / ln, ny / ln, 1.0 / ln
            diff = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
            hv = max(0.0, nx * HALF[0] + ny * HALF[1] + nz * HALF[2])
            k = 0.75 + (diff - LIGHT[2]) * 2.0 + 0.12 * mott.fbm(x / 16, y / 16, 2)
            col = (OBSIDIAN[0] * k, OBSIDIAN[1] * k, OBSIDIAN[2] * k)
            col = mix(col, SHEEN, 0.28 * hv ** 12)
            g = 0.8 * hv ** 70
            col = (col[0] + g, col[1] + g, col[2] + g * 1.05)
            img.over(i, col, a)
    return img.save("crust.png")


# Cracks, 256 x 256, white (tinted, added), tiled both ways: the crust's exact network as glow: alpha 1 down each crack,
# 0.5 at its edge (where the crust turns opaque), falling to nothing over about 5 pixels onto the plates.
def cracks():
    s = 256
    E, C, P, HW = crack_field()
    img = white(s, s)
    for i in range(s * s):
        e, hw = E[i], HW[i]
        if e < hw:
            a = 1.0 - 0.5 * smoothstep(hw * 0.4, hw, e)
        else:
            a = 0.5 * math.exp(-((e - hw) / 2.4) ** 2)
        img.a[i] = clamp(a)
    return img.save("cracks.png")


# The channel, 32 x 128, in its own colours, opaque, tiled down: the lava stream under the rail's channel: molten
# streaks (noise stretched down the stream, repeating over 128) through the heat ramp, hottest down the middle.
def channel():
    w, h = 32, 128
    img = Image(w, h, (0.0, 0.0, 0.0, 1.0))
    st = Noise(2201, 16, 8)
    st2 = Noise(2202, 16, 16)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            mid = math.exp(-((X - 16) / 6.0) ** 2)
            n = st.fbm(X / 3, Y / 16, 3)
            n2 = st2.fbm(X / 4, Y / 8, 2)
            t = 0.42 + 0.3 * mid + 0.22 * n + 0.08 * n2
            img.r[y * w + x], img.g[y * w + x], img.b[y * w + x] = ramp(HEAT, t)
    return img.save("channel.png")


# --- Light (white, its shape in the alpha) --------------------------------------------------------------------------

def glow():
    s = 128
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            r = math.hypot(x + 0.5 - 64, y + 0.5 - 64)
            img.a[y * s + x] = clamp((math.exp(-(r / 26.0) ** 2) * 0.85 + 0.15 * math.exp(-(r / 9.0) ** 2))
                                     * (1 - smoothstep(52.0, 63.0, r)))
    return img.save("glow.png")


def ember():
    s = 32
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            r = math.hypot(x + 0.5 - 16, y + 0.5 - 16)
            img.a[y * s + x] = clamp((math.exp(-(r / 2.2) ** 2) + 0.35 * math.exp(-(r / 6.0) ** 2))
                                     * (1 - smoothstep(12.0, 15.5, r)))
    return img.save("ember.png")


# Steam, 128 x 128: a soft irregular puff: a round falloff broken by noise (billows), clear at the file's edges.
def steam():
    s = 128
    img = white(s, s)
    n = Noise(2301, 16, 16)
    n2 = Noise(2302, 32, 32)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            ang = math.atan2(Y - 64, X - 64)
            r = math.hypot(X - 64, Y - 64) / (1 + 0.18 * n.at(math.cos(ang) * 2 + 8, math.sin(ang) * 2 + 8))
            body = math.exp(-(r / 30.0) ** 2)
            b = 0.55 + 0.45 * (0.5 + 0.5 * n.fbm(X / 10, Y / 10, 3)) + 0.1 * n2.fbm(X / 4, Y / 4, 2)
            img.a[y * s + x] = clamp(body * b * 0.9 * (1 - smoothstep(48.0, 62.0, math.hypot(X - 64, Y - 64))))
    return img.save("steam.png")


# The lip, 256 x 32, tiled along: the bright front of pouring lava: alpha highest down the middle row, soft above and
# below, its width and strength wandering a little along it; clear at the top and bottom rows.
def lip():
    w, h = 256, 32
    img = white(w, h)
    n = Noise(2401, 32, 4)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            wv = 2.6 + 0.8 * n.fbm(X / 8, 0.5, 2)
            amp = 0.88 + 0.12 * n.fbm(X / 8, 2.5, 2)
            off = 0.8 * n.fbm(X / 8, 1.5, 1)
            dy = abs(Y - 16 - off)
            a = amp * (math.exp(-(dy / wv) ** 2) * 0.8 + 0.25 * math.exp(-(dy / (wv * 3)) ** 2))
            a *= 1 - smoothstep(11.0, 15.5, abs(Y - 16))
            img.a[y * w + x] = clamp(a)
    return img.save("lip.png")


# The heat, 64 x 256: a glow rising: alpha 1 at the bottom row, to nothing at the top, its curve a little wavy;
# the same across every column.
def heat():
    w, h = 64, 256
    img = white(w, h)
    for y in range(h):
        t = (y + 0.5) / h
        a = t ** 1.6 * (1 + 0.05 * math.sin(t * TAU * 3.0) * t) if y < h - 1 else 1.0
        a = clamp(a) * smoothstep(0.0, 0.06, t)
        for x in range(w):
            img.a[y * w + x] = a
    return img.save("heat.png")


# The rim, 64 x 64: the molten edge of a melting column: alpha 1 at its top row, falling off down it (a quick glow, then
# a long soft tail), a little wavy across so the edge is not ruled; drawn ADD along the melting top.
def rim():
    w, h = 64, 64
    img = white(w, h)
    for y in range(h):
        t = (y + 0.5) / h
        for x in range(w):
            wobble = 0.06 * math.sin((x + 0.5) / w * TAU * 2) + 0.04 * math.sin((x + 0.5) / w * TAU * 5 + 1.3)
            d = min(1.0, max(0.0, t + wobble * t))
            a = 0.65 * math.exp(-(d / 0.12) ** 2) + 0.35 * (1 - d) ** 2.2
            img.a[y * w + x] = clamp(a)
    return img.save("rim.png")


# A drip, 32 x 64: a drop of molten metal falling: a round end at the bottom, tapering up to a thin tail; shaded as a
# body of revolution lit from the top left (greyscale, tinted), its shape in the alpha.
DRIP_C, DRIP_R, DRIP_TOP = (16.0, 50.0), 8.5, 5.0


def drip():
    w, h = 32, 64
    img = white(w, h)
    cx, cy = DRIP_C
    R = DRIP_R

    def half(Y):
        if Y >= cy:
            return math.sqrt(max(0.0, R * R - (Y - cy) ** 2))
        u = clamp((Y - DRIP_TOP) / (cy - DRIP_TOP))
        return 0.6 + (R - 0.6) * u ** 2.2

    for y in range(h):
        for x in range(w):
            n = 0
            for j in range(4):
                for i in range(4):
                    X, Y = x + (i + 0.5) / 4, y + (j + 0.5) / 4
                    if Y > DRIP_TOP and abs(X - cx) < half(Y):
                        n += 1
            if not n:
                continue
            X, Y = x + 0.5, y + 0.5
            hw = max(half(Y), 0.6)
            nx = clamp((X - cx) / hw, -0.99, 0.99)
            ny = clamp((Y - cy) / R, -0.99, 0.99) if Y > cy else -0.25 * (1 - clamp((Y - DRIP_TOP) / (cy - DRIP_TOP)))
            nz = math.sqrt(max(0.02, 1 - nx * nx - ny * ny))
            ln = math.sqrt(nx * nx + ny * ny + nz * nz)
            nx, ny, nz = nx / ln, ny / ln, nz / ln
            diff = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
            hv = max(0.0, nx * HALF[0] + ny * HALF[1] + nz * HALF[2])
            g = clamp(0.62 + 0.38 * diff + 0.5 * hv ** 30)
            i = y * w + x
            img.r[i] = img.g[i] = img.b[i] = g
            img.a[i] = n / 16.0
    return img.save("drip.png")


# A pool, 256 x 64: a molten pool seen from a little above: a wide flat ellipse, its edge wandering, greyscale (tinted):
# a bright raised rim, a mottled middle, a sheen toward its top left; its shape in the alpha, clear at the edges.
def pool():
    w, h = 256, 64
    img = white(w, h)
    n = Noise(2501, 16, 16)
    m = Noise(2502, 32, 8)
    cx, cy, rx, ry = 128.0, 33.0, 116.0, 23.0
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            ang = math.atan2((Y - cy) / ry, (X - cx) / rx)
            q = math.hypot((X - cx) / rx, (Y - cy) / ry) * (1 + 0.07 * n.fbm(math.cos(ang) * 3 + 8,
                                                                               math.sin(ang) * 3 + 8, 2))
            if q > 1.06:
                continue
            a = smoothstep(1.0, 0.96, q)
            rim = math.exp(-((q - 0.92) / 0.05) ** 2)
            mot = 0.5 + 0.5 * m.fbm(X / 8, Y / 4, 3)
            sheen = math.exp(-(((X - cx + rx * 0.35) / (rx * 0.35)) ** 2 + ((Y - cy + ry * 0.35) / (ry * 0.35)) ** 2))
            g = clamp(0.55 + 0.25 * mot + 0.3 * rim + 0.25 * sheen - 0.12 * (Y - cy) / ry)
            i = y * w + x
            img.r[i] = img.g[i] = img.b[i] = g
            img.a[i] = a
    return img.save("pool.png")


# Fire, 64 x 128: flames rising from a base along the bottom: five tongues of different heights wavering (noise),
# white-yellow at the core, a lighter grey to their edges (tinted orange), the shape in the alpha.
def fire():
    w, h = 64, 128
    img = white(w, h)
    nn = Noise(2601, 16, 16)
    tongues = [(32.0, 10.0, 14.0), (20.0, 40.0, 9.0), (44.0, 32.0, 10.0), (11.0, 70.0, 6.0), (53.0, 64.0, 6.0)]
    base = 118.0
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            best, core = 0.0, 0.0
            for tx, tip, W in tongues:
                if Y < tip:
                    continue
                u = clamp((Y - tip) / (base - tip))
                hw = W * u ** 0.6
                dx = X - tx - (1 - u) ** 1.4 * 4.0 * nn.fbm(X / 8, Y / 10, 2)
                c = clamp((hw - abs(dx)) / 1.6 + 0.5)
                best = max(best, c)
                core = max(core, clamp(1 - abs(dx) / max(hw, 0.01)) * (0.3 + 0.7 * u))
            # The base: a low mound of flame along the bottom, its foot soft.
            q = math.hypot((X - 32) / 29.0, (Y - 130) / 24.0)
            bed = smoothstep(1.0, 0.9, q) * (1 - smoothstep(126.0, 128.0, Y))
            best = max(best * (1 - smoothstep(124.0, 128.0, Y)), bed)
            core = max(core, bed * 0.7)
            i = y * w + x
            c = mix((0.78, 0.72, 0.66), (1.0, 1.0, 0.86), clamp(core * 1.2))
            img.r[i], img.g[i], img.b[i] = c
            img.a[i] = clamp(best)
    return img.save("fire.png")


# A lavafall, 64 x 256, tiled down: a stream falling down the middle, 24 to 30 wide, its edges wavy (whole cycles over
# 256 and repeating noise), a bright core with streaks running down it, greyscale (tinted, added), its shape in the
# alpha with soft edges, clear at the left and right.
def lavafall():
    w, h = 64, 256
    img = white(w, h)
    n = Noise(2701, 16, 16)
    st = Noise(2702, 16, 8)
    for y in range(h):
        Y = y + 0.5
        cx = 32 + 1.5 * math.sin(TAU * 2 * Y / h) + 1.0 * n.fbm(0.5, Y / 16, 2)
        hw = 13.5 + 1.5 * n.fbm(4.5, Y / 16, 2)
        for x in range(w):
            X = x + 0.5
            dx = abs(X - cx)
            a = smoothstep(hw + 2.0, hw - 2.0, dx)
            s = st.fbm(X / 4, Y / 32, 3)
            g = clamp(0.62 + 0.38 * math.exp(-(dx / (hw * 0.55)) ** 2) + 0.18 * s)
            a *= 0.85 + 0.15 * (0.5 + 0.5 * s)
            i = y * w + x
            img.r[i] = img.g[i] = img.b[i] = g
            img.a[i] = clamp(a)
    return img.save("lavafall.png")


FILES = {"body.png": (256, 256), "rail.png": (32, 256), "crown.png": (128, 32), "trim.png": (128, 16),
         "crest.png": (128, 128), "anvil.png": (128, 128), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64),
         "corner_bl.png": (64, 64), "corner_br.png": (64, 64), "tab.png": (128, 32), "tab_selected.png": (128, 32),
         "button_plain.png": (128, 32), "button.png": (128, 32), "button_danger.png": (128, 32),
         "lava.png": (256, 256), "crust.png": (256, 256), "cracks.png": (256, 256), "glow.png": (128, 128),
         "ember.png": (32, 32), "steam.png": (128, 128), "lip.png": (256, 32), "heat.png": (64, 256),
         "drip.png": (32, 64), "pool.png": (256, 64), "fire.png": (64, 128), "lavafall.png": (64, 256),
         "channel.png": (32, 128), "rim.png": (64, 64)}


def check():
    ok = check_files()
    for name, ways in (("body.png", (False, True)), ("rail.png", (False,)), ("crown.png", (True,)),
                       ("trim.png", (True,)), ("lava.png", (False, True)), ("crust.png", (False, True)),
                       ("cracks.png", (False, True)), ("lip.png", (True,)), ("lavafall.png", (False,)),
                       ("channel.png", (False,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "anvil.png", "glow.png", "ember.png", "steam.png", "drip.png", "pool.png"):
        ok &= check_edges(name)
    ok &= check_edges("crown.png", ("left", "right", "top"))
    ok &= check_edges("lip.png", ("left", "right"))
    ok &= check_edges("lavafall.png", ("top", "bottom"))
    ok &= check_edges("fire.png", ("bottom",))
    ok &= check_edges("corner_tl.png", ("top", "left"))
    ok &= check_edges("corner_tr.png", ("top", "right"))
    ok &= check_edges("corner_bl.png", ("bottom", "left"))
    ok &= check_edges("corner_br.png", ("bottom", "right"))
    for name in ("button_plain.png", "button.png", "button_danger.png"):
        ok &= check_middle(name, 12, 116)
    # The body: its mean, opaque.
    w, h, px = read_rgba("body.png")
    n = w * h
    mean = tuple(sum(p[c] for p in px) / n / 255 for c in range(3))
    opaque = all(p[3] == 255 for p in px)
    good = opaque and all(abs(mean[c] - BODY_MEAN[c]) < 0.006 for c in range(3))
    print("  body mean RGB (%.4f, %.4f, %.4f), opaque %s%s" % (mean + (opaque, "" if good else "  <-- FAILS")))
    ok &= good
    # The rail's clear channel.
    w, h, px = read_rgba("rail.png")
    clear = [x for x in range(w) if all(px[y * w + x][3] == 0 for y in range(h))]
    good = 8 <= len(clear) <= 10 and clear == list(range(clear[0], clear[0] + len(clear))) and 11 <= clear[0] <= 12
    print("  rail channel clear in columns %d..%d (%d wide)%s" % (clear[0], clear[-1], len(clear),
                                                                 "" if good else "  <-- FAILS"))
    ok &= good
    # The opaque tiles.
    for name in ("lava.png", "channel.png"):
        w, h, px = read_rgba(name)
        good = all(p[3] == 255 for p in px)
        ok &= good
        if name == "lava.png":
            vals = [p[0] / 255 for p in px]
            good &= min(vals) >= 0.449 and max(vals) <= 1.0 and all(p[0] == p[1] == p[2] for p in px)
            print("  lava greyscale %.3f..%.3f, mean %.3f, opaque%s" % (min(vals), max(vals), sum(vals) / len(vals),
                                                                       "" if good else "  <-- FAILS"))
        else:
            print("  channel opaque%s" % ("" if good else "  <-- FAILS"))
        ok &= good
    # The crust and its cracks agree.
    _, _, cr = read_rgba("crust.png")
    _, _, ck = read_rgba("cracks.png")
    bad = sum(1 for p, q in zip(cr, ck) if (q[3] > 127) != (p[3] < 128))
    lit = sum(1 for q in ck if q[3] > 127)
    share = bad / len(cr)
    good = share < 0.005
    print("  crust/cracks: %d of %d pixels disagree (%.3f%%); cracks over 0.5 on %.1f%%, crust clear on %.1f%%%s" % (
        bad, len(cr), share * 100, lit * 100 / len(cr), sum(1 for p in cr if p[3] == 0) * 100 / len(cr),
        "" if good else "  <-- FAILS"))
    ok &= good
    for name in ("tab.png", "tab_selected.png", "button_plain.png", "button.png", "button_danger.png"):
        col, lum, cov = stats(name)
        good = lum < 0.3 and cov > 0.9
        print("  plate %-17s mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
            name, col[0], col[1], col[2], lum, cov, "" if good else "  <-- FAILS"))
        ok &= good
    return ok


PREVIEWS = ["crest.png", "anvil.png", "corner_tl.png", "corner_tr.png", "corner_bl.png", "corner_br.png", "drip.png",
            "pool.png", "fire.png"]

MAKERS = [body, rail, crown, trim, crest, anvil, corners, tabs, buttons, lava, crust, cracks, channel, glow, ember,
          steam, lip, heat, rim, drip, pool, fire, lavafall]


def main():
    os.makedirs(OUT, exist_ok=True)
    only = set(sys.argv[1:])
    if "preview" in only:
        for name in PREVIEWS:
            w, h, _ = read_rgba(name)
            preview(name, 2 if w >= 64 else 1, max(1, h // 32))
        preview("crown.png", 2, 2)
        preview("trim.png", 2, 1)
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
