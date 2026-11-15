#!/usr/bin/env python3
# Makes the Races - Earthen theme's art (a BetterBags Next theme): the earthen, titan-forged beings of living stone; their
# capital Dornogal on the Isle of Dorn in Khaz Algar, carved from the land; the gems they ingest and the memory crystals
# they keep (warcraft.wiki.gg). Everything drawn here is this theme's own design in that spirit, no crest or game art
# copied. Cool blue-grey titan slate cut in large ashlar blocks for the body (fine chisel work, faint mineral flecks, a
# hair of azure light in a few joints); the raw quarry stone the bag is carved from; a titan-gold strip of inlaid gems
# (sapphire, emerald, amber, amethyst, ruby) down each side, each side its own drawing; a carved lintel set with sapphires
# along the top and a gold sill of tiny gems along the bottom; the emblem, a brilliant-cut sapphire in an octagonal gold
# mount with eight rays over a stone ring; a split geode of amethyst and sapphire crystals and the light of their tips; a
# floating titan rune-stone shard; slim gold corner fittings each holding a gem; slate tabs and buttons (titan blue,
# slate, ruby stone). The awakening: four titan runes, a ring of light with its ticks, a net of glowing cracks; stone dust
# and a cut gem (greyscale, for tinting by multiplication). Light (glow, geode_glow, mote, glint, runes, ring,
# cracks) is white, its shape in the alpha, so the theme tints it; dust and gem are greyscale for tinting; everything else
# is in its own colours. Lit from the top left: metal, gems and stone are height fields, coverage supersampled 4 x 4 at the
# edges, and shaded. Every random source is seeded: runs are byte-identical. Standard library only; the shared drawing
# helpers (PNG, height fields, checks) are tools/next_kultiran.py's, copied (by way of tools/next_dracthyr.py). Run from
# the addon's root:
#   python3 tools/next_earthen.py              (everything, then the checks)
#   python3 tools/next_earthen.py body crest   (only those)
#   python3 tools/next_earthen.py preview      (ASCII previews of the shapes, from the files written)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Earthen")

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
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55. Cool blue-grey titan slate, a lighter rough quarry
# stone, pale titan gold over a silvery base, titan-blue and ruby stone for the buttons, and the five gems.

BODY_MEAN = (0.10, 0.11, 0.13)
STONE_MEAN = (0.22, 0.23, 0.26)
SLATE = [(0.0, (0.008, 0.01, 0.014)), (0.3, (0.04, 0.045, 0.056)), (0.55, (0.1, 0.11, 0.13)),
         (0.8, (0.21, 0.225, 0.26)), (1.0, (0.44, 0.47, 0.53))]
QUARRY = [(0.0, (0.03, 0.032, 0.038)), (0.3, (0.1, 0.105, 0.12)), (0.55, (0.21, 0.22, 0.25)),
          (0.8, (0.36, 0.375, 0.42)), (1.0, (0.62, 0.64, 0.7))]
GOLD = [(0.0, (0.07, 0.062, 0.05)), (0.3, (0.38, 0.35, 0.28)), (0.55, (0.9, 0.78, 0.5)), (0.8, (0.97, 0.88, 0.64)),
        (1.0, (1.0, 0.95, 0.8))]
GOLD_HI = [(0.0, (0.12, 0.1, 0.07)), (0.3, (0.52, 0.46, 0.32)), (0.55, (1.0, 0.88, 0.6)), (0.8, (1.0, 0.94, 0.75)),
           (1.0, (1.0, 0.99, 0.92))]
TITAN_STONE = [(0.0, (0.01, 0.02, 0.04)), (0.3, (0.04, 0.08, 0.15)), (0.55, (0.09, 0.18, 0.32)),
               (0.8, (0.2, 0.36, 0.56)), (1.0, (0.5, 0.7, 0.92))]
RUBY_STONE = [(0.0, (0.03, 0.005, 0.008)), (0.3, (0.12, 0.02, 0.03)), (0.55, (0.28, 0.05, 0.07)),
              (0.8, (0.5, 0.14, 0.16)), (1.0, (0.85, 0.45, 0.45))]
GREY_GEM = [(0.0, (0.04, 0.04, 0.04)), (0.3, (0.2, 0.2, 0.2)), (0.55, (0.48, 0.48, 0.48)), (0.8, (0.8, 0.8, 0.8)),
            (1.0, (1.0, 1.0, 1.0))]
BRASS = GOLD
SHADE = (0.005, 0.007, 0.012)
JOINT = (0.018, 0.02, 0.026)
AZURE = (0.4, 0.75, 1.0)
TITAN_BLUE = (0.4, 0.75, 1.0)
SAPPHIRE = (0.25, 0.5, 1.0)
EMERALD = (0.25, 0.85, 0.5)
AMBER = (1.0, 0.7, 0.25)
AMETHYST = (0.7, 0.45, 1.0)
RUBY = (0.95, 0.25, 0.3)
GEMS = [SAPPHIRE, EMERALD, AMBER, AMETHYST, RUBY]


def gem(c):
    """A cut gem's ramp from its colour: deep in its shadow, near white where it catches the light."""
    return [(0.0, tuple(v * 0.06 for v in c)), (0.3, tuple(v * 0.26 for v in c)), (0.55, tuple(v * 0.6 for v in c)),
            (0.8, mix(c, (1, 1, 1), 0.2)), (1.0, mix(c, (1, 1, 1), 0.78))]


# --- Gems -----------------------------------------------------------------------------------------------------------
# A brilliant seen from above: an octagonal girdle (r its half width across the flats, sy its height over its width, rot
# where its first corner points), its crown the lowest of two rings of planes (eight bezel facets from the flats, eight
# star facets from the corners, steeper) under a flat table. Each facet shaded from its own plane, a little lighter or
# darker than its neighbours (as cut stones are), a thin dark line where two facets meet, a dark rim at the girdle, a hot
# highlight to the top left and a faint refraction to the bottom right. colour None: grey, for tinting by multiplication.

COS8 = math.cos(math.radians(22.5))


def oct_pts(cx, cy, r, sy=1.0, rot=22.5):
    R = r / COS8
    return [(cx + R * math.cos(math.radians(rot + 45 * k)), cy + sy * R * math.sin(math.radians(rot + 45 * k)))
            for k in range(8)]


def oct_sdf(cx, cy, r, sy=1.0, rot=22.5):
    return convex_sdf(oct_pts(cx, cy, r, sy, rot))[0]


def draw_gem(img, cx, cy, r, colour=None, sy=1.0, rot=22.5, table=0.36, seed=0, hl=1.0, gain=1.5):
    mat = GREY_GEM if colour is None else gem(colour)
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


def collet(m, cx, cy, r_in, r_out, z=0.6, sy=1.0, rot=22.5, bevel=1.0, top=0.9, ridge=0.25):
    """An octagonal gold setting round a gem: a ring between two octagons."""
    o, i = oct_sdf(cx, cy, r_out, sy, rot), oct_sdf(cx, cy, r_in, sy, rot)
    R = r_out / COS8
    m.shape(lambda x, y: max(o(x, y), -i(x, y)), (cx - R, cy - R * sy, cx + R, cy + R * sy), bevel=bevel, top=top,
            z=z, ridge=ridge)


# --- Body -----------------------------------------------------------------------------------------------------------
# The body, 256 x 256, opaque, tiled both ways: dark cool slate in four courses of large ashlar blocks (two or three a
# course, the joints of each course well clear of the next's), each block's face a little tilted and toned its own way,
# fine diagonal chisel strokes, faint mica and dark flecks. Each block's arris is rounded over 3 pixels, so the joint is a
# thin dark line whose lower-right side (the next block's top-left edge, facing the light) is a faint lighter lip. A
# hair of azure light runs in a few stretches of joint. Rescaled to average BODY_MEAN.

COURSES = [(0.0, 60.0, [0.0, 104.0, 184.0]), (60.0, 128.0, [52.0, 140.0, 220.0]),
           (128.0, 192.0, [24.0, 128.0, 200.0]), (192.0, 256.0, [60.0, 160.0])]


def ashlar(X, Y):
    """(distance to the nearest joint, block id) at (X, Y), wrapping over 256."""
    Y %= 256.0
    X %= 256.0
    for ci, (y0, y1, joints) in enumerate(COURSES):
        if Y < y1:
            break
    dy = min(Y - y0, y1 - Y)
    dx = min(abs(wrap_d(X - j, 256.0)) for j in joints)
    b = sum(1 for j in joints if j <= X) - 1
    b %= len(joints)
    return min(dx, dy), ci * 4 + b


def arris(d):
    return 1.6 * smoothstep(0.3, 3.4, d)


def body():
    s = 256
    rng = random.Random(9101)
    tilt = [(rng.uniform(-0.05, 0.05), rng.uniform(-0.05, 0.05), rng.uniform(-1, 1)) for _ in range(16)]
    dirs = [rng.random() < 0.5 for _ in range(16)]
    chisA = Noise(9102, 64, 16)
    chisB = Noise(9103, 64, 16)
    alb = Noise(9104, 16, 16)
    # The chisel strokes as a height field on the pixel grid (both diagonals; each block takes one), its slope wrapping.
    ca, cb = [0.0] * (s * s), [0.0] * (s * s)
    for y in range(s):
        for x in range(s):
            ca[y * s + x] = chisA.fbm((x + y) / 4.0, (x - y) / 16.0, 2)
            cb[y * s + x] = chisB.fbm((x - y) / 4.0, (x + y) / 16.0, 2)

    def cgrad(field, x, y):
        x, y = int(x) % s, int(y) % s
        return ((field[y * s + (x + 1) % s] - field[y * s + (x - 1) % s]) * 0.5,
                (field[((y + 1) % s) * s + x] - field[((y - 1) % s) * s + x]) * 0.5)

    def colour(X, Y):
        d, bid = ashlar(X, Y)
        gx = (arris(ashlar(X + 0.5, Y)[0]) - arris(ashlar(X - 0.5, Y)[0]))
        gy = (arris(ashlar(X, Y + 0.5)[0]) - arris(ashlar(X, Y - 0.5)[0]))
        tx, ty, tv = tilt[bid]
        cx_, cy_ = cgrad(ca if dirs[bid] else cb, X, Y)
        fade = smoothstep(1.5, 4.0, d)
        n = norm3(-(gx + tx + 0.35 * cx_ * fade), -(gy + ty + 0.35 * cy_ * fade), 1.0)
        t = 0.55 + (dot_l(n) - LIGHT[2]) * 1.3 + 0.035 * tv + 0.04 * alb.fbm(X / 16, Y / 16, 2)
        col = ramp(SLATE, t)
        return mix(col, JOINT, 0.92 * cover(d - 0.6, 0.7))

    base = [None] * (s * s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            if ashlar(X, Y)[0] > 2.0:
                base[y * s + x] = colour(X, Y)
                continue
            acc = [0.0, 0.0, 0.0]
            for j in range(4):
                for i in range(4):
                    c = colour(X + (i + 0.5) / 4 - 0.5, Y + (j + 0.5) / 4 - 0.5)
                    for k in range(3):
                        acc[k] += c[k] / 16
            base[y * s + x] = tuple(acc)
    # Flecks: a pinch of mica (bright, cool) and dark grains, soft dots, away from the joints.
    for _ in range(260):
        fx, fy = rng.uniform(0, s), rng.uniform(0, s)
        bright = rng.random() < 0.55
        amt = rng.uniform(0.25, 0.55) if bright else rng.uniform(0.3, 0.6)
        rr = rng.uniform(0.45, 0.8)
        for y in range(int(fy) - 2, int(fy) + 3):
            for x in range(int(fx) - 2, int(fx) + 3):
                X, Y = x % s + 0.5, y % s + 0.5
                if ashlar(X, Y)[0] < 2.5:
                    continue
                g = amt * math.exp(-(math.hypot(wrap_d(X - fx, s), wrap_d(Y - fy, s)) / rr) ** 2)
                if g < 0.01:
                    continue
                i = (y % s) * s + x % s
                c = base[i]
                base[i] = mix(c, (0.5, 0.55, 0.64), g) if bright else tuple(v * (1 - g) for v in c)
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    n = s * s
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / n)
        chans[c][:] = [b[c] * k for b in base]
    # The azure veins: a hair of light along a few stretches of joint (where a slow noise is high).
    vn = Noise(9105, 8, 8)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            d = ashlar(X, Y)[0]
            if d > 4:
                continue
            on = smoothstep(0.42, 0.62, vn.fbm(X / 32, Y / 32, 2))
            if on <= 0:
                continue
            a = on * (0.4 * cover(d - 0.35, 0.5) + 0.12 * math.exp(-(d / 1.6) ** 2))
            img.lighten(y * s + x, AZURE, a)
    return img.save("body.png")


# --- Stone ----------------------------------------------------------------------------------------------------------
# The raw block, 256 x 256, opaque, tiled both ways: rough quarry slate (lighter than the body), broad lumps and fine
# grain, pitted (small craters with a faint rim), struck by the chisel (short V grooves), no joints. Its height field
# shaded from the top left, pits and grooves darker in their depths. Rescaled to average STONE_MEAN.

def stone():
    s = 256
    n1, n2, n3, alb = Noise(9201, 8, 8), Noise(9202, 32, 32), Noise(9203, 64, 64), Noise(9204, 16, 16)
    H = [0.0] * (s * s)
    cav = [0.0] * (s * s)
    for y in range(s):
        for x in range(s):
            H[y * s + x] = (3.4 * n1.fbm(x / 32, y / 32, 3) + 1.1 * n2.fbm(x / 8, y / 8, 2)
                            + 0.4 * n3.fbm(x / 4, y / 4, 1))
    rng = random.Random(9205)

    def stamp(cx, cy, R, fn):
        for y in range(int(cy - R), int(cy + R) + 2):
            for x in range(int(cx - R), int(cx + R) + 2):
                v = fn(wrap_d(x + 0.5 - cx, s), wrap_d(y + 0.5 - cy, s))
                if v:
                    i = (y % s) * s + x % s
                    H[i] += v
                    if v < 0:
                        cav[i] = max(cav[i], -v)

    for _ in range(110):
        r = rng.uniform(0.9, 3.4)

        def pit(dx, dy, r=r):
            d = math.hypot(dx, dy)
            return -1.3 * r * 0.6 * math.exp(-(d / r) ** 2) + 0.2 * math.exp(-((d - 1.4 * r) / (0.5 * r)) ** 2)

        stamp(rng.uniform(0, s), rng.uniform(0, s), r * 3, pit)
    for _ in range(46):
        a = rng.uniform(0.3, 1.2) * (1 if rng.random() < 0.5 else -1) + (math.pi / 2 if rng.random() < 0.3 else 0)
        L, w = rng.uniform(5, 13), rng.uniform(1.0, 1.9)
        ex, ey = L * math.cos(a), L * math.sin(a)

        def strike(dx, dy, ex=ex, ey=ey, w=w):
            d = sd_segment(dx, dy, 0, 0, ex, ey)
            return -1.0 * max(0.0, 1 - d / w)

        stamp(rng.uniform(0, s), rng.uniform(0, s), L + 3, strike)
    base = []
    for y in range(s):
        for x in range(s):
            i = y * s + x
            gx = (H[y * s + (x + 1) % s] - H[y * s + (x - 1) % s]) * 0.5
            gy = (H[((y + 1) % s) * s + x] - H[((y - 1) % s) * s + x]) * 0.5
            n = norm3(-gx * 0.9, -gy * 0.9, 1.0)
            t = 0.55 + (dot_l(n) - LIGHT[2]) * 1.2 + 0.07 * alb.fbm(x / 16, y / 16, 2)
            col = ramp(QUARRY, t)
            k = 1 - 0.45 * clamp(cav[i] / 1.5)
            base.append(tuple(c * k for c in col))
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    for c in range(3):
        k = STONE_MEAN[c] / (sum(b[c] for b in base) / (s * s))
        chans[c][:] = [b[c] * k for b in base]
    return img.save("stone.png")


def stone_tone(seed, px, py, amp=0.08):
    n = Noise(seed, px, py)
    return lambda x, y: amp * n.fbm(x / 4, y / 4, 2)


# --- Inlay ----------------------------------------------------------------------------------------------------------
# The inlay, 32 x 256, tiled down (down the bag's inner side, its edge on the left): a channel of slate between a gold
# rail along the bag's edge and a thin gold fillet inside, five cut gems (sapphire, emerald, amber, amethyst, ruby) every
# 51.2 in octagonal gold collets, a small gold lozenge between each. inlay_outer.png: the same for the outer side, its
# rail on the right: its shapes mirrored, its height field shaded afresh, so it is still lit from the top left.

def inlay_art(right):
    w, h = 32, 256
    img = Image(w, h)
    mapping = (lambda x, y: (w - x, y)) if right else None
    tone = stone_tone(9301, 8, 64)
    st = Metal()
    st.shape(lambda x, y: sd_box(x, y, 16.5, 128, 12.0, 200, 0.0), (4.5, -80, 28.5, 336), bevel=1.6, top=1.2)
    st.build(w, h)
    st.draw(img, SLATE, shade=0.5, offset=(1.0, 1.4), blur=1.0, spec=0.2, gloss=20, mapping=mapping,
            tone=(lambda x, y: tone(w - x, y)) if right else tone)
    g = Metal()
    g.bar([(5.4, -40), (5.4, 296)], 1.9, 1.9, 0.6)
    g.bar([(27.4, -40), (27.4, 296)], 0.95, 0.95, 0.4)
    sp = 256 / 5
    for k in range(-1, 6):
        cy = sp / 2 + sp * k
        collet(g, 16.5, cy, 5.6, 8.4, z=0.8)
        my = cy + sp / 2
        g.facets([(16.5 - 2.6, my), (16.5, my - 4.2), (16.5 + 2.6, my), (16.5, my + 4.2)], bevel=0.6, top=0.6, z=0.6,
                 ridge=0.4)
    g.build(w, h)
    g.draw(img, GOLD, shade=0.5, offset=(0.9, 1.3), blur=0.8, spec=0.55, gloss=24, mapping=mapping)
    gx = w - 16.5 if right else 16.5
    for k in range(-1, 6):
        cy = sp / 2 + sp * k
        draw_gem(img, gx, cy, 6.0, GEMS[k % 5], seed=k % 5)
    return img


def inlay():
    inlay_art(False).save("inlay.png")
    return inlay_art(True).save("inlay_outer.png")


# --- Lintel and sill ------------------------------------------------------------------------------------------------
# The lintel, 128 x 32, tiled across (along the top): a carved slate band (y 3 to 19) between gold rails, a titan step
# meander incised along it, a sapphire every 64 in a gold lozenge, a thin gold fillet below; clear below that.

def lintel():
    w, h = 128, 32
    img = Image(w, h)
    band = Metal()
    band.shape(lambda x, y: sd_box(x, y, 64, 11.2, 90, 8.2, 0.5), (-30, 2, 158, 20.5), bevel=1.4, top=1.1)
    band.build(w, h)
    band.draw(img, SLATE, shade=0, spec=0.2, gloss=20, tone=stone_tone(9401, 32, 8))
    L = Lines(margin=4)
    for c in (0.0, 64.0):
        pts = [(c - 20, 11.2), (c - 14, 11.2), (c - 14, 7.2), (c - 6, 7.2), (c - 6, 15.2), (c + 6, 15.2), (c + 6, 7.2),
               (c + 14, 7.2), (c + 14, 11.2), (c + 20, 11.2)]
        L.add_tiled(pts, px=128)
    L.build(w, h)
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if img.a[i] < 0.5:
                continue
            X, Y = x + 0.5, y + 0.5
            d = L.dist(X, Y)
            img.darken(i, 0.6 * cover(d - 0.55, 0.6))
            lip = L.dist(X - 1.0, Y - 1.0)
            if d > 0.6:
                img.lighten(i, (0.3, 0.32, 0.37), 0.5 * cover(lip - 0.55, 0.6))
    g = Metal()
    g.bar([(-20, 2.4), (148, 2.4)], 1.6, 1.6, 0.4)
    g.bar([(-20, 20.0), (148, 20.0)], 1.4, 1.4, 0.4)
    g.bar([(-20, 24.4), (148, 24.4)], 0.75, 0.75, 0.2)
    for c in (32.0, 96.0):
        dia, box = convex_sdf([(c - 11, 11.2), (c, 0.8), (c + 11, 11.2), (c, 21.6)])
        hole = oct_sdf(c, 11.2, 4.8)
        g.shape(lambda x, y, dia=dia, hole=hole: max(dia(x, y), -hole(x, y)), box, bevel=0.9, top=0.9, z=0.9,
                ridge=0.15)
    g.tile(128)
    g.build(w, h)
    g.draw(img, GOLD, shade=0.5, offset=(0.8, 1.3), blur=0.8, spec=0.55, gloss=24)
    for c in (32.0, 96.0):
        draw_gem(img, c, 11.2, 5.4, SAPPHIRE, seed=1)
    return img.save("lintel.png")


# The sill, 128 x 16, tiled across (along the bottom): a satin gold band between two bright rails, five angular gold
# lozenges holding tiny gems in order (sapphire, emerald, amber, amethyst, ruby), a gold bead between each.

def sill():
    w, h = 128, 16
    img = Image(w, h)
    band = Metal()
    band.shape(lambda x, y: sd_box(x, y, 64, 7.4, 80, 5.2, 0.5), (-20, 2, 148, 13), bevel=1.2, top=0.9)
    band.tile(128)
    band.build(w, h)
    band.draw(img, GOLD, shade=0.45, offset=(0.6, 1.0), blur=0.6, spec=0.3, gloss=20, tone=lambda x, y: -0.2)
    g = Metal()
    g.bar([(-20, 2.8), (148, 2.8)], 0.85, 0.85, 0.5)
    g.bar([(-20, 12.0), (148, 12.0)], 0.85, 0.85, 0.5)
    sp = 128 / 5
    for k in range(-1, 6):
        c = sp / 2 + sp * k
        dia, box = convex_sdf([(c - 7.0, 7.4), (c, 1.3), (c + 7.0, 7.4), (c, 13.5)])
        hole = oct_sdf(c, 7.4, 2.9)
        g.shape(lambda x, y, dia=dia, hole=hole: max(dia(x, y), -hole(x, y)), box, bevel=0.8, top=0.9, z=0.9,
                ridge=0.15)
        g.dome(c + sp / 2, 7.4, 1.3, 0.5)
    g.tile(128)
    g.build(w, h)
    g.draw(img, GOLD, shade=0.5, offset=(0.6, 0.9), blur=0.6, spec=0.6, gloss=24)
    for k in range(5):
        draw_gem(img, sp / 2 + sp * k, 7.4, 3.3, GEMS[k], seed=k, gain=1.7)
    return img.save("sill.png")


# --- Emblem ---------------------------------------------------------------------------------------------------------
# The crest, 128 x 128: a brilliant-cut sapphire (table, star and bezel facets) in an octagonal titan-gold mount, eight
# short gold rays from its corners over a thin carved stone ring, gold beads on the ring between the rays.

def crest():
    s, c = 128, 64.0
    img = Image(s, s)
    ring = Metal()
    ring.shape(lambda x, y: max(math.hypot(x - c, y - c) - 55.0, 46.0 - math.hypot(x - c, y - c)), (8, 8, 120, 120),
               bevel=2.0, top=1.4, ridge=0.1)
    ring.build(s, s)
    ring.draw(img, SLATE, shade=0.55, offset=(1.2, 1.8), blur=1.2, spec=0.25, gloss=20, tone=stone_tone(9601, 32, 32))
    # Carved notches round the ring: short incised radial lines, lit lip on their lower right.
    L = Lines(margin=4)
    for k in range(16):
        a = math.radians(11.25 + 22.5 * k)
        L.add([(c + 47.5 * math.cos(a), c + 47.5 * math.sin(a)), (c + 53.5 * math.cos(a), c + 53.5 * math.sin(a))])
    L.build(s, s)
    for y in range(s):
        for x in range(s):
            i = y * s + x
            if img.a[i] < 0.5:
                continue
            d = L.dist(x + 0.5, y + 0.5)
            img.darken(i, 0.6 * cover(d - 0.5, 0.6))
            if d > 0.6:
                img.lighten(i, (0.3, 0.32, 0.37), 0.4 * cover(L.dist(x - 0.5, y - 0.5) - 0.5, 0.6))
    g = Metal()
    for k in range(8):
        a = math.radians(22.5 + 45 * k)
        ux, uy, px, py = math.cos(a), math.sin(a), -math.sin(a), math.cos(a)
        b = 33.0
        g.facets([(c + ux * b + px * 5.2, c + uy * b + py * 5.2), (c + ux * 56 , c + uy * 56),
                  (c + ux * b - px * 5.2, c + uy * b - py * 5.2), (c + ux * (b - 3), c + uy * (b - 3))],
                 bevel=0.8, top=0.8, z=0.8, ridge=0.45)
        a2 = math.radians(45 * k)
        g.dome(c + 50.5 * math.cos(a2), c + 50.5 * math.sin(a2), 2.0, 1.0)
    collet(g, c, c, 25.6, 35.0, z=1.2, bevel=1.4, top=1.2, ridge=0.18)
    g.build(s, s)
    g.draw(img, GOLD, shade=0.55, offset=(1.1, 1.6), blur=1.0, spec=0.6, gloss=24)
    # A fine engraved line round the mount's face.
    ol = oct_sdf(c, c, 30.4)
    for y in range(s):
        for x in range(s):
            i = y * s + x
            if img.a[i] > 0.5:
                img.darken(i, 0.35 * cover(abs(ol(x + 0.5, y + 0.5)) - 0.35, 0.6))
    draw_gem(img, c, c, 26.4, SAPPHIRE, seed=2, table=0.34, gain=1.1, hl=0.8)
    return img.save("crest.png")


def glow():
    s = 128
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 64, y + 0.5 - 64)
            img.a[y * s + x] = math.exp(-(d / 26.0) ** 2) * (1 - smoothstep(52.0, 62.0, d))
    return img.save("glow.png")


# --- Geode ----------------------------------------------------------------------------------------------------------
# A split geode, 128 x 128: a rough slate rind (its outline broken by noise), its cut face a ring of agate bands paling
# to chalcedony at the cavity's lip; inside, amethyst points growing in from the wall and a cluster of sapphire points
# in the middle seen end on (hexagonal pyramids). The rind casts its shadow into the cavity. geode_glow.png: white, the
# light of the crystals' tips only, a hot core and a soft halo each, inside the cavity.

GEO_C = (64.0, 66.0)


def geode_parts():
    cx, cy = GEO_C
    rn, cn = Noise(9501, 16, 1), Noise(9502, 16, 1)

    def r_out(a):
        return 50.0 + 3.4 * rn.fbm(a / TAU * 16, 0.5, 3)

    def r_in(a):
        return 31.0 + 2.2 * cn.fbm(a / TAU * 16, 0.5, 2)

    rng = random.Random(9503)
    amethyst, tips = [], []
    n = 24
    for k in range(n):
        a = TAU * (k + rng.uniform(-0.3, 0.3)) / n
        rb = r_in(a) + 3.0
        L = rng.uniform(10.0, 15.0)
        hw = rng.uniform(2.8, 3.9)
        d = a + math.pi + rng.uniform(-0.28, 0.28)
        ux, uy, px, py = math.cos(d), math.sin(d), -math.sin(d), math.cos(d)
        bx, by = cx + rb * math.cos(a), cy + rb * math.sin(a)
        tip = (bx + ux * L, by + uy * L)
        amethyst.append(([(bx - px * hw, by - py * hw), (bx + px * hw, by + py * hw),
                          (bx + ux * L * 0.66 + px * hw * 0.92, by + uy * L * 0.66 + py * hw * 0.92), tip,
                          (bx + ux * L * 0.66 - px * hw * 0.92, by + uy * L * 0.66 - py * hw * 0.92)],
                         rng.uniform(0.0, 1.0)))
        tips.append((tip[0], tip[1], 0.75))
    sapphire = []
    spots = [(0, 0, 7.4)] + [(11.5 * math.cos(TAU * k / 6 + 0.3), 11.5 * math.sin(TAU * k / 6 + 0.3), 5.8)
                             for k in range(6)]
    for k, (ox, oy, r) in enumerate(spots):
        x, y = cx - 1 + ox + rng.uniform(-1, 1), cy + oy + rng.uniform(-1, 1)
        rot = rng.uniform(0, 60)
        pts = [(x + r * math.cos(math.radians(rot + 60 * j)), y + r * math.sin(math.radians(rot + 60 * j)))
               for j in range(6)]
        sapphire.append((pts, 3.0 + (2.0 if k == 0 else rng.uniform(0, 1.2))))
        tips.append((x, y, 1.0))
    return r_out, r_in, amethyst, sapphire, tips


def geode_rind(r_out, r_in):
    cx, cy = GEO_C
    rough = Noise(9504, 32, 32)

    def sdf(x, y):
        dx, dy = x - cx, y - cy
        r, a = math.hypot(dx, dy), math.atan2(dy, dx)
        return max(r - r_out(a), r_in(a) - r)

    def height(x, y):
        dx, dy = x - cx, y - cy
        r, a = math.hypot(dx, dy), math.atan2(dy, dx)
        ro, ri = r_out(a), r_in(a)
        face = smoothstep(0.0, 8.0, ro - r)
        lip = smoothstep(0.0, 2.2, r - ri)
        rg = rough.fbm(x / 4, y / 4, 3)
        return 6.0 * face * lip + rg * (1.8 * (1 - face) + 0.25 * face) + 0.6 * rough.fbm(x / 2, y / 2, 1) * (1 - face)

    return sdf, height


def geode():
    s = 128
    cx, cy = GEO_C
    img = Image(s, s)
    r_out, r_in, amethyst, sapphire, _ = geode_parts()
    sdf, height = geode_rind(r_out, r_in)
    # The cavity's floor, deep and dark.
    for y in range(s):
        for x in range(s):
            dx, dy = x + 0.5 - cx, y + 0.5 - cy
            r, a = math.hypot(dx, dy), math.atan2(dy, dx)
            if r < r_in(a) + 3:
                img.over(y * s + x, (0.035, 0.025, 0.06), 1.0)
    am = Metal()
    for pts, z in amethyst:
        am.facets(pts, bevel=0.7, top=0.6, z=z, ridge=0.6)
    am.build(s, s)
    am.draw(img, gem(AMETHYST), shade=0.55, offset=(0.8, 1.2), blur=0.9, spec=0.7, gloss=30, gain=1.4)
    sa = Metal()
    for pts, z in sapphire:
        sa.facets(pts, bevel=0.6, top=0.5, z=z, ridge=0.75)
    sa.build(s, s)
    sa.draw(img, gem(SAPPHIRE), shade=0.6, offset=(0.9, 1.3), blur=0.9, spec=0.8, gloss=30, gain=1.5)
    shadow(img, (0, 0, s, s), lambda x, y: cover(sdf(x, y)), (2.0, 2.8), 2.0, 0.75, clip=True)
    shadow(img, (0, 0, s, s), lambda x, y: cover(sdf(x, y)), (1.6, 2.2), 1.6, 0.5)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            d = sdf(X, Y)
            if d > 1.2:
                continue
            if d < -1.2:
                cov = 1.0
            else:
                cov = sum(1 for j in range(4) for i in range(4)
                          if sdf(X + (i + 0.5) / 4 - 0.5, Y + (j + 0.5) / 4 - 0.5) < 0) / 16.0
                if cov <= 0:
                    continue
            gx = (height(X + 0.5, Y) - height(X - 0.5, Y))
            gy = (height(X, Y + 0.5) - height(X, Y - 0.5))
            n = norm3(-gx, -gy, 1.0)
            dx, dy = X - cx, Y - cy
            r, a = math.hypot(dx, dy), math.atan2(dy, dx)
            ro, ri = r_out(a), r_in(a)
            face = smoothstep(4.5, 7.5, ro - r)
            depth = r - ri
            bands = 0.5 + 0.5 * math.sin(depth * 1.7 + 1.5 * math.sin(a * 3.0))
            agate = mix((0.16, 0.18, 0.24), (0.42, 0.47, 0.58), bands * smoothstep(13.0, 3.0, depth))
            agate = mix(agate, (0.6, 0.65, 0.78), smoothstep(3.0, 1.0, depth))
            rough_c = ramp(SLATE, 0.55)
            base = mix(rough_c, agate, face)
            lf = clamp(1.0 + (dot_l(n) - LIGHT[2]) * 2.0, 0.2, 1.9)
            sp = (0.08 + 0.3 * face) * dot_h(n) ** 28
            col = tuple(clamp(b * lf + sp) for b in base)
            img.over(y * s + x, col, cov)
    return img.save("geode.png")


def geode_glow():
    s = 128
    img = white(s, s)
    cx, cy = GEO_C
    _, r_in, _, _, tips = geode_parts()
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            dx, dy = X - cx, Y - cy
            inside = 1 - smoothstep(-1.0, 1.5, math.hypot(dx, dy) - r_in(math.atan2(dy, dx)))
            if inside <= 0:
                continue
            a = 0.0
            for tx, ty, k in tips:
                d = math.hypot(X - tx, Y - ty)
                if d > 16:
                    continue
                v = k * (cover(d - 1.0, 0.8) + 0.42 * math.exp(-(d / 4.5) ** 2))
                a = a + v * (1 - a) if v < 1 else 1.0
            img.a[y * s + x] = clamp(a) * inside
    return img.save("geode_glow.png")


# --- Shard, motes, glints -------------------------------------------------------------------------------------------
# A floating rune-stone, 64 x 128: a tall titan-blue crystal shard (six long facets meeting in a ridge), a gold band
# round its waist with an engraved line, a small rune glowing faintly in its upper half.

SHARD = [(32.0, 4.0), (43.5, 25.0), (41.5, 99.0), (32.0, 123.0), (22.0, 97.0), (20.5, 23.0)]


def shard():
    w, h = 64, 128
    img = Image(w, h)
    sdf, box = convex_sdf(SHARD)
    m = Metal()
    m.shape(sdf, box, bevel=0.8, top=0.6, ridge=0.55)
    m.build(w, h)
    m.draw(img, gem(TITAN_BLUE), shade=0.55, offset=(1.2, 1.8), blur=1.2, spec=0.6, gloss=30, gain=1.1)
    L = Lines(margin=8)
    L.add([(32.0, 31.0), (32.0, 53.0)])
    L.add([(25.5, 44.0), (32.0, 37.5), (38.5, 44.0)])
    L.add([(27.5, 53.0), (36.5, 53.0)])
    L.build(w, h)
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if img.a[i] < 0.5:
                continue
            d = L.dist(x + 0.5, y + 0.5)
            img.darken(i, 0.55 * cover(d - 1.3, 0.7))
            img.lighten(i, (0.85, 0.97, 1.0), 0.95 * cover(d - 0.45, 0.6))
    g = Metal()
    g.shape(lambda x, y: max(sd_box(x, y, 32, 66, 16, 4.0, 0.0), sdf(x, y) - 1.4), (17, 61, 47, 71), bevel=1.0, top=1.0,
            z=0.5, ridge=0.1)
    g.build(w, h)
    g.draw(img, GOLD, shade=0.6, offset=(0.9, 1.4), blur=0.9, spec=0.6, gloss=24)
    for y in range(61, 72):
        for x in range(16, 48):
            i = y * w + x
            if img.a[i] > 0.5:
                img.darken(i, 0.4 * cover(abs(y + 0.5 - 66.0) - 0.4, 0.6) * cover(sdf(x + 0.5, y + 0.5) + 0.6, 0.6))
    return img.save("shard.png")


def mote():
    s = 32
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 16, y + 0.5 - 16)
            a = math.exp(-(d / 2.6) ** 2) + 0.4 * math.exp(-(d / 6.5) ** 2)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(12.0, 15.0, d))
    return img.save("mote.png")


def glint():
    s = 32
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5 - 16, y + 0.5 - 16
            d = math.hypot(X, Y)
            star = math.exp(-(abs(X) * abs(Y)) / 2.0) * math.exp(-(d / 9.0) ** 2)
            diag = 0.3 * math.exp(-(abs(X + Y) * abs(X - Y)) / 3.0) * math.exp(-(d / 4.5) ** 2)
            img.a[y * s + x] = clamp(0.85 * star + diag + 0.75 * math.exp(-(d / 2.0) ** 2)) * (
                1 - smoothstep(13.0, 15.5, d))
    return img.save("glint.png")


# --- Corners --------------------------------------------------------------------------------------------------------
# A small bag's corners, 64 x 64: a slim gold L along the two edges, its arms ending in points, a fine tapering fillet
# inside each arm, an octagonal collet at the corner holding a sapphire; drawn for each corner, its height read where it
# lands so each is lit from the top left.

def corners():
    s = 64
    m = Metal()
    sdf, box = poly([(0.5, 0.5), (46, 0.5), (57, 3.0), (46, 5.5), (5.5, 5.5), (5.5, 46), (3.0, 57), (0.5, 46)])
    m.shape(sdf, box, bevel=1.1, top=0.9, ridge=0.2)
    m.bar([(15.5, 9.6), (40, 9.6)], 1.0, 0.35, 0.3)
    m.bar([(9.6, 15.5), (9.6, 40)], 1.0, 0.35, 0.3)
    collet(m, 11.0, 11.0, 3.8, 6.4, z=0.8, bevel=0.8, top=0.8)
    m.build(s, s)
    for name, fx, fy in (("corner_tl.png", False, False), ("corner_tr.png", True, False),
                         ("corner_bl.png", False, True), ("corner_br.png", True, True)):
        img = Image(s, s)

        def mapping(x, y, fx=fx, fy=fy):
            return (s - x if fx else x), (s - y if fy else y)

        m.draw(img, GOLD, shade=0.55, offset=(1.0, 1.4), blur=0.9, spec=0.55, gloss=22, mapping=mapping)
        draw_gem(img, s - 11.0 if fx else 11.0, s - 11.0 if fy else 11.0, 4.2, SAPPHIRE, seed=3, gain=1.7)
        img.save(name)


# --- Controls -------------------------------------------------------------------------------------------------------

def plate(material, outer, w=128, h=32, bevel=2.2, tone=None, rim=None, rim_w=1.6, glow=0.0, glow_col=TITAN_BLUE,
          dark_bevel=0.35, spec=0.4):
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
                img.lighten(i, glow_col, glow * (0.3 * math.exp(-(e / 2.4) ** 2) + 0.06))
                img.lighten(i, mix(glow_col, (1, 1, 1), 0.55), glow * 0.85 * cover(e - 0.35, 0.6))
    if rim:
        b = Metal()
        b.shape(lambda x, y: max(outer(x, y), -(outer(x, y) + rim_w)), (0, 0, w, h), bevel=0.8, top=0.8, z=0.3)
        b.build(w, h)
        b.draw(img, rim, shade=0.35, offset=(0.5, 0.8), blur=0.6, spec=0.5, gloss=22)
    return img


TAB_OUTER = convex_sdf([(1.0, 16.0), (14.0, 1.0), (127.5, 1.0), (127.5, 31.0), (14.0, 31.0)])[0]


def tabs():
    st = stone_tone(9701, 32, 8, 0.06)

    def tone(x, y, lift=0.0):
        return lift + st(x, y) - 0.07 * (y - 16) / 16

    plate(SLATE, TAB_OUTER, tone=tone, rim=GOLD, rim_w=1.2).save("tab.png")
    plate(SLATE, TAB_OUTER, tone=lambda x, y: tone(x, y, 0.04), rim=GOLD_HI, rim_w=1.6, glow=0.7).save(
        "tab_selected.png")


BUTTON_OUTER = convex_sdf([(0.5, 8.0), (8.0, 0.5), (120.0, 0.5), (127.5, 8.0), (127.5, 24.0), (120.0, 31.5),
                           (8.0, 31.5), (0.5, 24.0)])[0]


def buttons():
    def rows(y):
        # Two facets meeting a little above the middle: the upper one catching the light. Same in every column.
        return -0.1 * (y - 16) / 16 + 0.05 * smoothstep(13.0, 12.0, y)

    for name, material, lift in (("button.png", TITAN_STONE, -0.06), ("button_plain.png", SLATE, 0.0),
                                 ("button_danger.png", RUBY_STONE, -0.04)):
        img = plate(material, BUTTON_OUTER, tone=lambda x, y, lift=lift: rows(y) + lift, rim=GOLD, rim_w=1.5,
                    dark_bevel=0.4)
        g = Metal()
        for cx in (6.0, 122.0):
            g.facets([(cx - 2.6, 16), (cx, 12.6), (cx + 2.6, 16), (cx, 19.4)], bevel=0.5, top=0.6, z=1.0, ridge=0.5)
        g.build(128, 32)
        g.draw(img, GOLD, shade=0.4, offset=(0.4, 0.6), blur=0.5, spec=0.7, gloss=26)
        img.save(name)


# --- The awakening --------------------------------------------------------------------------------------------------
# Runes, 512 x 128, light: four frames, each an invented angular titan glyph (straight strokes, chevrons, a circle, dots)
# within about 100 pixels, centred, a hot core stroke in a soft halo. The ring, 256 x 256, light: a thin circle of
# radius 118 with a tick every 30 degrees pointing in. Cracks, 256 x 256, light, tiled both ways: a sparse branching net.

RUNES = [
    ([[(0, -42), (0, 42)], [(-26, -4), (0, -28), (26, -4)], [(-20, 30), (20, 30)]], [(-14, 12, 2.6), (14, 12, 2.6)]),
    ([[(0, -44), (34, 0), (0, 44), (-34, 0), (0, -44)], [(0, -22), (0, 22)], [(-12, 0), (12, 0)]],
     [(0, -32, 2.4), (0, 32, 2.4)]),
    ([[(-36, -24), (-36, -34), (36, -34), (36, -24)], [(-30, -18), (0, 8), (30, -18)], [(-30, 4), (0, 30), (30, 4)]],
     [(0, 40, 2.8)]),
    ([[(0, -44), (0, -27)], [(-13, 9), (-32, 40)], [(13, 9), (32, 40)], [(-32, 40), (-18, 40)], [(18, 40), (32, 40)]],
     [(0, -6, 3.0)]),
]


def runes():
    w, h = 512, 128
    img = white(w, h)
    for k, (strokes, dots) in enumerate(RUNES):
        ox, oy = 64 + 128 * k, 64
        L = Lines(margin=14)
        for pts in strokes:
            L.add([(ox + x, oy + y) for x, y in pts])
        if k == 3:
            L.add(circle_pts(ox, oy - 6, 20, 72))
        L.build(w, h)
        ds = [(ox + x, oy + y, r) for x, y, r in dots]

        def dist(x, y, L=L, ds=ds):
            d = L.dist(x, y)
            for dx, dy, r in ds:
                d = min(d, max(0.0, math.hypot(x - dx, y - dy) - r + 0.9))
            return d

        glow_paint(img, dist, (128 * k, 0, 128 * k + 128, h), core=1.1, halo=3.8, halo_a=0.5)
    return img.save("runes.png")


def ring():
    s = 256
    img = white(s, s)
    L = Lines(margin=14)
    L.add(circle_pts(128, 128, 118, 480))
    for k in range(12):
        a = math.radians(30 * k - 90)
        L.add([(128 + 118 * math.cos(a), 128 + 118 * math.sin(a)), (128 + 104 * math.cos(a), 128 + 104 * math.sin(a))])
        a2 = math.radians(30 * k - 75)
        L.add([(128 + 118 * math.cos(a2), 128 + 118 * math.sin(a2)),
               (128 + 112.5 * math.cos(a2), 128 + 112.5 * math.sin(a2))])
    L.build(s, s)
    glow_paint(img, L.dist, core=0.8, halo=3.0, halo_a=0.5)
    return img.save("ring.png")


def cracks():
    s = 256
    img = white(s, s)
    rng = random.Random(9901)
    L = Lines(margin=14)

    def anywhere(x, y):
        return True

    # Roots spread over a 3 x 3 grid (each jittered in its cell), so the net covers the tile evenly.
    for k in range(9):
        x, y = (k % 3 + rng.uniform(0.15, 0.85)) * s / 3, (k // 3 + rng.uniform(0.15, 0.85)) * s / 3
        hd = rng.uniform(0, TAU)
        main = crack_walk(rng, x, y, hd, rng.uniform(55, 95), anywhere, step=(3.0, 6.5), jitter=0.65)
        L.add_tiled(main, 256, 256)
        for _ in range(rng.randint(2, 3)):
            if len(main) < 4:
                break
            bx, by = main[rng.randint(1, len(main) - 2)]
            br = crack_walk(rng, bx, by, hd + rng.choice((-1, 1)) * rng.uniform(0.6, 1.2), rng.uniform(18, 45),
                            anywhere, step=(2.5, 5.0), jitter=0.7)
            L.add_tiled(br, 256, 256)
    L.build(s, s)
    glow_paint(img, L.dist, core=0.6, halo=2.8, halo_a=0.45)
    return img.save("cracks.png")


def dust():
    s = 128
    img = Image(s, s)
    n1, n2 = Noise(9811, 16, 16), Noise(9812, 32, 32)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5 - 64, y + 0.5 - 64
            r = math.hypot(X, Y)
            rr = r / 46.0 + 0.24 * n1.fbm(x / 10, y / 10, 3)
            a = (1 - smoothstep(0.3, 1.0, rr)) * (0.72 + 0.28 * n2.fbm(x / 4, y / 4, 2)) * (1 - smoothstep(54.0, 62.0, r))
            v = 0.8 + 0.08 * n2.fbm(x / 6 + 9, y / 6 + 5, 2)
            img.r[y * s + x] = img.g[y * s + x] = img.b[y * s + x] = v
            img.a[y * s + x] = clamp(a) * 0.9
    return img.save("dust.png")


def gem_png():
    img = Image(64, 64)
    draw_gem(img, 32.0, 32.0, 23.0, None, sy=1.12, seed=4, table=0.36)
    return img.save("gem.png")


gem_png.__name__ = "gem"


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "stone.png": (256, 256), "inlay.png": (32, 256), "inlay_outer.png": (32, 256),
         "lintel.png": (128, 32), "sill.png": (128, 16), "crest.png": (128, 128), "glow.png": (128, 128),
         "geode.png": (128, 128), "geode_glow.png": (128, 128), "shard.png": (64, 128), "mote.png": (32, 32),
         "glint.png": (32, 32), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64), "corner_bl.png": (64, 64),
         "corner_br.png": (64, 64), "tab.png": (128, 32), "tab_selected.png": (128, 32), "button.png": (128, 32),
         "button_plain.png": (128, 32), "button_danger.png": (128, 32), "runes.png": (512, 128),
         "ring.png": (256, 256), "cracks.png": (256, 256), "dust.png": (128, 128), "gem.png": (64, 64)}


def check_inside(name, under):
    """Every lit pixel of name lies on under's drawn pixels."""
    w, h, px = read_rgba(name)
    _, _, upx = read_rgba(under)
    out = sum(1 for p, q in zip(px, upx) if p[3] > 0 and q[3] == 0)
    ok = out == 0
    print("  inside %-14s %-12s pixels outside %d%s" % (name, under, out, "" if ok else "  <-- FAILS"))
    return ok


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


def check_grey(name):
    w, h, px = read_rgba(name)
    worst = max(max(p[0], p[1], p[2]) - min(p[0], p[1], p[2]) for p in px if p[3] > 0)
    ok = worst <= 1
    print("  grey %-16s largest channel spread %d%s" % (name, worst, "" if ok else "  <-- FAILS"))
    return ok


def coverage(name, cut=8):
    w, h, px = read_rgba(name)
    return sum(1 for p in px if p[3] > cut) / (w * h)


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("stone.png", (True, False)), ("inlay.png", (False,)),
                       ("inlay_outer.png", (False,)), ("lintel.png", (True,)), ("sill.png", (True,)),
                       ("cracks.png", (True, False))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "glow.png", "geode.png", "geode_glow.png", "shard.png", "mote.png", "glint.png",
                 "runes.png", "ring.png", "dust.png", "gem.png"):
        ok &= check_edges(name)
    ok &= check_edges("lintel.png", ("left", "right", "top"))
    ok &= check_edges("sill.png", ("left", "right"))
    ok &= check_edges("inlay.png", ("top", "bottom"))
    ok &= check_edges("inlay_outer.png", ("top", "bottom"))
    ok &= check_edges("corner_tl.png", ("top", "left"))
    ok &= check_edges("corner_tr.png", ("top", "right"))
    ok &= check_edges("corner_bl.png", ("bottom", "left"))
    ok &= check_edges("corner_br.png", ("bottom", "right"))
    ok &= check_frames("runes.png", 128)
    for name in ("button_plain.png", "button.png", "button_danger.png"):
        ok &= check_middle(name)
    ok &= check_inside("geode_glow.png", "geode.png")
    ok &= check_grey("gem.png")
    ok &= check_grey("dust.png")
    for name, mean, lim in (("body.png", BODY_MEAN, 0.13), ("stone.png", STONE_MEAN, 0.26)):
        col, lum, cov = stats(name)
        good = lum < lim and cov > 0.99 and all(abs(col[c] - mean[c]) < 0.01 for c in range(3))
        print("  %-9s mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
            name, col[0], col[1], col[2], lum, cov, "" if good else "  <-- FAILS"))
        ok &= good
    for name in ("tab.png", "tab_selected.png", "button_plain.png", "button.png", "button_danger.png"):
        col, lum, cov = stats(name)
        good = lum < 0.32 and cov > 0.85
        print("  plate %-17s mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
            name, col[0], col[1], col[2], lum, cov, "" if good else "  <-- FAILS"))
        ok &= good
    c = coverage("cracks.png")
    good = 0.12 <= c <= 0.3
    print("  cracks.png near a line %.2f of the tile%s" % (c, "" if good else "  <-- FAILS"))
    ok &= good
    return ok


PREVIEWS = ["crest.png", "geode.png", "shard.png", "gem.png", "corner_tl.png"]

MAKERS = [body, stone, inlay, lintel, sill, crest, glow, geode, geode_glow, shard, mote, glint, corners, tabs, buttons,
          runes, ring, cracks, dust, gem_png]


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
