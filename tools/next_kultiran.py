#!/usr/bin/env python3
# Makes the Races - Kul Tiran theme's art (a BetterBags Next theme): Boralus and the Kul Tiran fleet; "roughhewn wooden
# planks", sea-weathered timber, "amber-lit windows and walkway lanterns", "iron-reinforced locks", galleons under sail,
# the heritage armour's golden anchor, and the tidesages, priests of wave and storm. Dark weathered timber, brass, rope
# hemp, navy, sea teal, foam white, amber lantern light and sail canvas cream. A dark ship's deck for the body (planks
# with staggered butt joints, tar seams, faint grain and nail heads); a twisted three-strand hemp rope down the sides; a
# timber beam along the top inlaid with a brass running-wave (Vitruvian) scroll between brass beads; a brass rail over
# sea-blue scalloped wave tiles along the bottom; the theme's own emblem (a brass anchor over a ship's wheel, a hemp
# rope coiled round its shank); a brass ship's lantern glowing amber; brass corner plates drawn for each corner, an
# engraved wave on each arm; timber tabs (the chosen one brass-edged and lantern-lit) and buttons (timber, navy lacquer
# and red lacquer, brass-rimmed). The sail: cream canvas in stitched panels and a timber yard with rope gaskets. The
# sea: a breaking wave's crest, deep translucent water with caustic ripples. Art in its own colours is drawn untinted;
# light (glow, sigil, spray, wind, foam, bubble) is white, its shape in the alpha, so the theme tints it. Everything is
# lit from the top left: brass and timber are drawn as one height field of round bars, bevelled shapes and domes, their
# coverage supersampled 4 x 4 at the edges, and shaded; rope and spars are shaded as cylinders. Every random source is
# seeded: runs are byte-identical. Standard library only. Run from the addon's root:
#   python3 tools/next_kultiran.py              (everything, then the checks)
#   python3 tools/next_kultiran.py body crest   (only those)
#   python3 tools/next_kultiran.py preview      (ASCII previews of the shapes, from the files written)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "KulTiran")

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
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55.

BODY_MEAN = (0.11, 0.085, 0.07)
# Brass: flat about (0.72, 0.55, 0.26), lit edges to a pale gold.
BRASS = [(0.0, (0.09, 0.055, 0.02)), (0.3, (0.36, 0.25, 0.10)), (0.55, (0.72, 0.55, 0.26)),
         (0.8, (0.93, 0.78, 0.46)), (1.0, (1.0, 0.95, 0.76))]
# Dark weathered timber, a warm brown-grey.
TIMBER = [(0.0, (0.015, 0.011, 0.009)), (0.3, (0.06, 0.045, 0.036)), (0.55, (0.135, 0.104, 0.084)),
          (0.8, (0.26, 0.205, 0.155)), (1.0, (0.47, 0.39, 0.30))]
# Timber warmed by lantern light (the chosen tab).
TIMBER_WARM = [(0.0, (0.025, 0.014, 0.008)), (0.3, (0.08, 0.05, 0.027)), (0.55, (0.17, 0.11, 0.06)),
               (0.8, (0.34, 0.23, 0.12)), (1.0, (0.70, 0.52, 0.30))]
# Varnished wheel timber, lighter than the deck so the crest's wheel reads on it.
WHEEL_WOOD = [(0.0, (0.04, 0.022, 0.012)), (0.3, (0.17, 0.10, 0.05)), (0.55, (0.36, 0.23, 0.12)),
              (0.8, (0.56, 0.39, 0.22)), (1.0, (0.86, 0.68, 0.45))]
NAVY_LACQUER = [(0.0, (0.008, 0.012, 0.025)), (0.3, (0.03, 0.05, 0.10)), (0.55, (0.075, 0.115, 0.21)),
                (0.8, (0.17, 0.25, 0.40)), (1.0, (0.50, 0.60, 0.75))]
RED_LACQUER = [(0.0, (0.03, 0.006, 0.005)), (0.3, (0.10, 0.02, 0.016)), (0.55, (0.24, 0.05, 0.035)),
               (0.8, (0.45, 0.12, 0.08)), (1.0, (0.85, 0.48, 0.38))]
# Rope hemp.
HEMP = [(0.0, (0.07, 0.05, 0.025)), (0.3, (0.30, 0.235, 0.14)), (0.55, (0.62, 0.51, 0.34)),
        (0.8, (0.80, 0.69, 0.50)), (1.0, (0.95, 0.88, 0.72))]
NAVY = (0.1, 0.16, 0.28)
TEAL = (0.15, 0.45, 0.5)
FOAM = (0.92, 0.96, 0.98)
AMBER = (1.0, 0.72, 0.35)
CANVAS = (0.9, 0.85, 0.72)
DEEP = (0.08, 0.2, 0.28)
TAR = (0.02, 0.015, 0.012)
SHADE = (0.012, 0.009, 0.007)


def wood_tone(seed, px, py, sx, sy, amount=0.06):
    """A wood grain tone for relief: long streaks along x (a noise repeating every px * sx across)."""
    n = Noise(seed, px, py)
    return lambda x, y: amount * n.fbm(x / sx, y / sy, 3)


# --- The running-wave scroll ----------------------------------------------------------------------------------------
# A wave rising from the trough under the curl before it, over its crest and curling clockwise into a spiral (the
# crest breaking to the right); in strip coordinates (u along, v down), one wave every P, its spiral round (cx, cy).

def scroll_wave(cx, cy, R=6.5, P=32.0, n=60):
    spiral = []
    for i in range(n + 1):
        t = i / n
        th = math.radians(-180 + 450 * t)
        r = R - (R - 1.6 * R / 6.5) * t
        spiral.append((cx + r * math.cos(th), cy + r * math.sin(th)))
    # The bottom of the curl before (its first pass, at 90 degrees) runs on into the trough and up this one's back.
    rb = R - (R - 1.6 * R / 6.5) * 0.6
    p0 = (cx - P, cy + rb)
    trough = bezier(p0, (cx - P + 0.6 * R * 1.25, cy + R * 1.15), (cx - R, cy + R * 1.25), (cx - R, cy), 24)
    return [trough, spiral]


# --- Resting art ----------------------------------------------------------------------------------------------------

# The body, 256 x 256, opaque, tiled both ways: a dark ship's deck. Planks run across, 32 tall (tar seams at 16 + 32k,
# so none runs along the wrap), each row two planks long with its butt joints staggered from the row above; the plank
# edges eased (lit from the top left), a fine grain of long streaks, each plank a slightly different tone, a weathered
# tone wandering over the deck, and iron nail heads beside each butt joint. Every noise repeats over 256; the whole is
# rescaled so it averages BODY_MEAN.
PLANK, SEAM0 = 32, 16
JOINTS = (40, 100, 70, 20, 115, 55, 85, 30)


def body():
    s = 256
    n = s * s
    rng = random.Random(2101)
    plank_tone = [[rng.uniform(-1, 1) for _ in range(2)] for _ in range(8)]
    grain = Noise(2102, 8, 128)
    grain2 = Noise(2103, 32, 128)
    weather = Noise(2104, 4, 4)
    nails = []
    for row in range(8):
        top = SEAM0 + PLANK * row
        for j in (JOINTS[row], JOINTS[row] + 128):
            for dx in (-4.5, 4.5):
                for dy in (10.0, 22.0):
                    nails.append(((j + dx) % s, (top + dy) % s))
    H = [0.0] * n
    info = [None] * n
    for y in range(s):
        Y = y + 0.5
        r = int(math.floor((Y - SEAM0) / PLANK))
        row = r % 8
        v = Y - SEAM0 - PLANK * r
        for x in range(s):
            X = x + 0.5
            j0 = JOINTS[row]
            seg = 0 if j0 <= X < j0 + 128 else 1
            dj = min(abs(wrap_d(X - j0, s)), abs(wrap_d(X - j0 - 128, s)))
            g = grain.fbm(X / 32 + seg * 3, Y / 2 + row * 5, 3)
            g2 = grain2.fbm(X / 8 + seg * 5, Y / 2 + row * 7, 2)
            ease = smoothstep(0.0, 3.0, v) * smoothstep(0.0, 3.0, PLANK - v) * smoothstep(0.0, 2.2, dj)
            H[y * s + x] = 1.4 * ease + 0.22 * g + 0.08 * g2
            info[y * s + x] = (row, seg, v, dj, g, g2)
    base = [None] * n
    for y in range(s):
        for x in range(s):
            i = y * s + x
            row, seg, v, dj, g, g2 = info[i]
            X, Y = x + 0.5, y + 0.5
            gx = (H[y * s + (x + 1) % s] - H[y * s + (x - 1) % s]) * 0.5
            gy = (H[((y + 1) % s) * s + x] - H[((y - 1) % s) * s + x]) * 0.5
            nx, ny = -gx, -gy
            ln = math.sqrt(nx * nx + ny * ny + 1.0)
            diff = (nx * LIGHT[0] + ny * LIGHT[1] + LIGHT[2]) / ln
            t = 0.07 * plank_tone[row][seg] + 0.08 * weather.fbm(X / 64, Y / 64, 3) + 0.10 * g + 0.05 * g2
            k = (1 + t) * (1 + (diff - LIGHT[2]) * 1.1)
            col = (BODY_MEAN[0] * k, BODY_MEAN[1] * k * (1 - 0.03 * t), BODY_MEAN[2] * k * (1 - 0.06 * t))
            # Tar in the seams and the butt joints.
            ds = min(v, PLANK - v)
            tar = max(cover(ds - 0.75, 0.8), cover(dj - 0.45, 0.8))
            col = mix(col, TAR, tar)
            # Nail heads: a dark ring round a small dome of dull iron, lit from the top left.
            for nx_, ny_ in nails:
                ddx, ddy = wrap_d(X - nx_, s), wrap_d(Y - ny_, s)
                if abs(ddx) > 3 or abs(ddy) > 3:
                    continue
                dn = math.hypot(ddx, ddy)
                lit = clamp(0.5 - 0.45 * (ddx + ddy) / 1.4)
                col = mix(col, mix((0.03, 0.025, 0.022), (0.24, 0.21, 0.18), lit), cover(dn - 1.3, 0.8))
                col = mix(col, TAR, 0.5 * cover(abs(dn - 1.7) - 0.35, 0.7))
            base[i] = col
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / n)
        chans[c][:] = [b[c] * k for b in base]
    return img.save("body.png")


# The rope, 32 x 256, repeating down the bag's side (drawn 24 wide): a twisted three-strand hemp rope 18 thick down
# the middle, shaded as a cylinder; its strands spiral round it (one passes every 16 rows), each strand
# a bulge with a dark groove between, a fine fibre tone. Transparent at the sides.
ROPE_R, ROPE_PITCH = 9.0, 16.0


def rope():
    w, h = 32, 256
    img = Image(w, h)
    cx = w / 2
    fib = Noise(2201, 16, 64)

    def fn(x, y):
        c = cover(abs(x - cx) - ROPE_R)
        if c <= 0:
            return 0.0, 0.0, 0.0
        u = clamp((x - cx) / ROPE_R, -0.995, 0.995)
        rim = math.sqrt(1 - u * u)
        ph = (y + 8.0 + math.asin(u) * ROPE_PITCH / math.pi) / ROPE_PITCH
        f = ph - math.floor(ph)
        bul = math.sqrt(max(0.0, 1 - (2 * f - 1) ** 2))
        return c, ROPE_R * rim + 2.6 * bul * rim, (1 - bul) ** 3

    relief(img, (0, 0, w, h), fn, HEMP, depth=1.0, gain=1.0, spec=0.12, gloss=10, cavity=0.8,
           tone=lambda x, y: 0.06 * fib.fbm(x / 2, y / 4, 2))
    return img.save("rope.png")


# The crown, 128 x 32, repeating along the top (drawn 24 tall): a dark timber beam (rows 0 to 23) with eased edges and
# a grain, its face inlaid with a brass running-wave scroll (four waves to the tile) between a row of brass beads
# along each edge. Transparent below the beam, but for its soft shadow.

def crown():
    w, h = 128, 32
    img = Image(w, h)
    beam = Metal()
    beam.shape(lambda x, y: abs(y - 11.75) - 11.75, (-8, -1, w + 8, 23.5), bevel=2.2, top=1.4)
    beam.build(w, h)
    beam.draw(img, TIMBER, shade=0.55, offset=(0.8, 1.4), blur=1.0, spec=0.12, gloss=14,
              tone=wood_tone(2301, 16, 16, 8, 2))
    brass = Metal()
    for k in range(4):
        for pl in scroll_wave(14.0 + 32 * k, 11.5):
            brass.bar(pl, 0.95, z=0.3)
    for k in range(32):
        brass.dome(2.0 + 4 * k, 2.4, 1.3, 0.4)
        brass.dome(2.0 + 4 * k, 21.0, 1.3, 0.4)
    brass.tile(px=w)
    brass.build(w, h)
    brass.draw(img, BRASS, shade=0.45, offset=(0.6, 0.9), blur=0.7, spec=0.5, gloss=22)
    return img.save("crown.png")


# The trim, 128 x 16, repeating along the bottom (drawn 10 tall): a brass rail (rows 0 to 5) with a small rivet every
# 16, over a band of scalloped wave tiles (seigaiha: rows of overlapping fans 16 wide, a pale crest line and a fainter
# arc inside it, sea teal under the crest darkening to navy), the rail's shadow on them.

def trim():
    w, h = 128, 16
    img = Image(w, h)
    for y in range(h):
        for x in range(w):
            if y >= 3:
                img.over(y * w + x, mix(DEEP, NAVY, 0.4), 1.0)
    R = 8.0
    for k in range(4):
        cy = 8.0 + 4.0 * k
        off = 8.0 if k % 2 else 0.0
        for y in range(max(0, int(cy - R - 1)), min(h, int(cy + R + 2))):
            for x in range(w):
                X, Y = x + 0.5, y + 0.5
                dx = wrap_d(X - off, 16.0)
                dy = Y - cy
                d = math.hypot(dx, dy)
                c = cover(d - R, 0.9)
                if c <= 0:
                    continue
                # Each fan brightest just under its crest (more so toward the top left), darker deeper in.
                lit = clamp(1 - (R - d) / 4.5) * clamp(0.8 - 0.3 * dx / R)
                col = mix(mix(DEEP, NAVY, 0.25), TEAL, lit)
                line = max(0.8 * cover(abs(d - (R - 0.75)) - 0.4, 0.8), 0.4 * cover(abs(d - (R - 2.7)) - 0.35, 0.8))
                col = mix(col, mix(TEAL, FOAM, 0.6), line)
                img.over(y * w + x, col, c)
    rail = Metal()
    rail.shape(lambda x, y: abs(y - 2.75) - 2.75, (-8, -1, w + 8, 5.5), bevel=1.4, top=1.0)
    for k in range(8):
        rail.shape(lambda x, y, k=k: math.hypot(x - 8.0 - 16 * k, y - 2.8) - 1.7, (5 + 16 * k, 0, 11 + 16 * k, 6),
                   bevel=1.4, top=0.7, z=1.0)
    rail.tile(px=w)
    rail.build(w, h)
    rail.draw(img, BRASS, shade=0.5, offset=(0.6, 1.0), blur=0.8, spec=0.5, gloss=22)
    return img.save("trim.png")


# The crest, 128 x 128 (drawn 56): the theme's own emblem. A ship's wheel of varnished timber (eight spokes running to
# handles, a timber rim with a brass stud between each pair of spokes, a timber hub) behind a brass anchor (a ring at
# the top, a stock across, a shank tapering down to the crown, two curved arms ending in flukes), a hemp rope coiled
# round the shank. Transparent round it; nothing reaches the edges.

def crest():
    s = 128
    img = Image(s, s)
    cx, cy = 64.0, 64.0
    spin = 22.5
    spokes = Metal()
    for k in range(8):
        a = math.radians(spin + 45 * k)
        ca, sa = math.cos(a), math.sin(a)
        spokes.bar([(cx + 7 * ca, cy + 7 * sa), (cx + 44 * ca, cy + 44 * sa)], 2.8, 2.3)
        spokes.bar([(cx + 44 * ca, cy + 44 * sa), (cx + 49 * ca, cy + 49 * sa), (cx + 53.5 * ca, cy + 53.5 * sa)],
                   2.9, 2.3, knob=3.3)
    spokes.build(s, s)
    spokes.draw(img, WHEEL_WOOD, shade=0.5, offset=(1.0, 1.4), blur=1.0, spec=0.15, gloss=14,
                tone=wood_tone(2401, 16, 16, 8, 8, 0.05))
    rim = Metal()
    rim.shape(lambda x, y: abs(math.hypot(x - cx, y - cy) - 40.5) - 3.8, (16, 16, 112, 112), bevel=1.8, top=1.3)
    rim.shape(lambda x, y: math.hypot(x - cx, y - cy) - 9.5, (54, 54, 74, 74), bevel=2.0, top=1.2, z=0.4)
    rim.build(s, s)
    rim.draw(img, WHEEL_WOOD, shade=0.55, offset=(1.0, 1.4), blur=1.0, spec=0.18, gloss=14,
             tone=wood_tone(2402, 16, 16, 8, 8, 0.06))
    studs = Metal()
    for k in range(8):
        a = math.radians(spin + 22.5 + 45 * k)
        studs.dome(cx + 40.5 * math.cos(a), cy + 40.5 * math.sin(a), 1.9, 0.6)
    studs.build(s, s)
    studs.draw(img, BRASS, shade=0.4, offset=(0.6, 0.9), blur=0.7, spec=0.6, gloss=24)
    # The rope's turns behind the shank (only their ends show either side of it).
    turns = [52.0, 59.5, 67.0, 74.5]
    back = Metal()
    for ty in turns:
        back.bar(bezier((cx + 6.2, ty - 3.5), (cx + 3, ty - 0.5), (cx - 3, ty + 2.5), (cx - 6.2, ty + 4.0), 12),
                 1.7)
    back.build(s, s)
    back.draw(img, HEMP, shade=0.4, offset=(0.8, 1.1), blur=0.8, spec=0.1, gloss=10,
              tone=lambda x, y: -0.12 + 0.08 * math.sin((x + y) * 1.7))
    # The anchor.
    anchor = Metal()
    anchor.bar(circle_pts(cx, 19.5, 6.3), 1.9, z=0.2)
    anchor.bar([(cx, 25.0), (cx, 99.0)], 3.0, 3.9, z=1.0)
    anchor.bar([(cx - 22.0, 33.0), (cx + 22.0, 33.0)], 2.3, z=1.6)
    anchor.dome(cx - 23.0, 33.0, 3.1, 1.6)
    anchor.dome(cx + 23.0, 33.0, 3.1, 1.6)
    acx, acy, ar = cx, 70.0, 29.0
    for side in (1, -1):
        pts = []
        for i in range(25):
            deg = 90 - side * 68 * i / 24
            pts.append((acx + ar * math.cos(math.radians(deg)), acy + ar * math.sin(math.radians(deg))))
        anchor.bar(pts, 3.6, 2.3, z=0.8)
        th = math.radians(90 - side * 68)
        tx, ty = acx + ar * math.cos(th), acy + ar * math.sin(th)
        dx, dy = side * math.sin(th), -side * math.cos(th)
        rx, ry = math.cos(th), math.sin(th)
        fl = [(tx + dx * 10.0, ty + dy * 10.0), (tx + rx * 5.4 - dx * 2.5, ty + ry * 5.4 - dy * 2.5),
              (tx - rx * 4.2 - dx * 2.0, ty - ry * 4.2 - dy * 2.0)]
        anchor.facets(fl, bevel=1.2, top=1.0, z=1.0, ridge=0.25)
    anchor.dome(cx, 99.0, 4.2, 0.6)
    anchor.build(s, s)
    anchor.draw(img, BRASS, shade=0.6, offset=(1.1, 1.6), blur=1.1, spec=0.6, gloss=22)
    # The rope's turns across the front of the shank.
    front = Metal()
    for ty in turns:
        front.bar(bezier((cx - 6.2, ty - 4.0), (cx - 2.5, ty - 4.6), (cx + 2.5, ty - 4.4), (cx + 6.2, ty - 3.5), 12),
                  1.8, z=4.0)
    front.build(s, s)
    front.draw(img, HEMP, shade=0.55, offset=(0.8, 1.2), blur=0.8, spec=0.12, gloss=10,
               tone=lambda x, y: 0.08 * math.sin((x - y) * 1.7))
    return img.save("crest.png")


# The lantern, 64 x 128: a brass ship's lantern standing on its base. A ring and a finial on a domed top (a band round
# it), a cap band, the glass between brass corner posts, a middle post and two guard wires, glowing warm amber from a
# small flame inside (a glint down the left pane), a bottom band, a flared base on a foot plate (its foot at row 122).
# Transparent round it.

LANTERN_DROP = 6


def lantern():
    w, h = 64, 128
    img = Image(w, h)
    cx = 32.0
    fx, fy = cx, 66.0
    gx0, gx1, gy0, gy1 = 18.0, 46.0, 34.0, 94.0
    for y in range(int(gy0) - 1, int(gy1) + 1):
        for x in range(int(gx0) - 1, int(gx1) + 1):
            X, Y = x + 0.5, y + 0.5
            c = cover(sd_box(X, Y, cx, (gy0 + gy1) / 2, (gx1 - gx0) / 2, (gy1 - gy0) / 2))
            if c <= 0:
                continue
            d = math.hypot((X - fx) * 1.15, Y - fy)
            col = mix((0.32, 0.14, 0.04), AMBER, math.exp(-(d / 20.0) ** 2))
            col = mix(col, (1.0, 0.86, 0.6), 0.6 * math.exp(-(d / 7.0) ** 2))
            # The flame: a teardrop, white-hot at its root.
            q = math.hypot((X - fx) / 2.6, (Y - fy - 1.5) / (5.5 if Y < fy + 1.5 else 3.0))
            col = mix(col, (1.0, 0.97, 0.88), cover((q - 1.0) * 2.6, 1.0))
            # A glint down the left pane, the panes a little darker toward their edges.
            col = mix(col, (1.0, 0.93, 0.8), 0.22 * math.exp(-((X - 21.5) / 1.1) ** 2) * smoothstep(gy0, gy0 + 8, Y))
            edge = min(X - gx0, gx1 - X, Y - gy0, gy1 - Y)
            col = mix(col, (0.18, 0.07, 0.02), 0.35 * (1 - smoothstep(0, 5, edge)))
            img.over(y * w + x, col, c)
    frame = Metal()
    frame.bar(circle_pts(cx, 8.5, 4.0), 1.3, z=0.0)
    frame.dome(cx, 14.0, 2.2, 0.5)
    frame.shape(lambda x, y: max(math.hypot(x - cx, y - 31.0) - 14.5, y - 31.5), (17, 15, 47, 32), bevel=4.5, top=3.0)
    frame.bar([(cx - 12.2, 23.5), (cx + 12.2, 23.5)], 0.85, z=2.4)
    frame.shape(lambda x, y: sd_box(x, y, cx, 32.5, 17.5, 2.6, 1.0), (14, 29, 50, 36), bevel=1.3, top=1.3, z=0.6)
    for px_ in (gx0 + 0.6, gx1 - 0.6):
        frame.bar([(px_, gy0), (px_, gy1)], 1.8, z=0.4)
    frame.bar([(cx, gy0), (cx, gy1)], 1.2, z=0.4)
    for wy in (51.0, 79.0):
        frame.bar([(gx0, wy), (gx1, wy)], 0.75, z=0.9)
    frame.shape(lambda x, y: sd_box(x, y, cx, 95.5, 17.5, 2.6, 1.0), (14, 92, 50, 99), bevel=1.3, top=1.3, z=0.6)
    sdf, box = convex_sdf([(17.5, 98.0), (46.5, 98.0), (50.0, 110.5), (14.0, 110.5)])
    frame.shape(sdf, box, bevel=2.2, top=1.4, z=0.2)
    frame.shape(lambda x, y: sd_box(x, y, cx, 113.0, 21.0, 2.8, 1.0), (10, 109, 54, 116), bevel=1.3, top=1.2, z=0.3)
    frame.build(w, h)
    frame.draw(img, BRASS, shade=0.55, offset=(1.0, 1.4), blur=1.0, spec=0.55, gloss=22)
    # The amber light on the brass round the glass.
    for y in range(int(gy0) - 6, int(gy1) + 6):
        for x in range(int(gx0) - 6, int(gx1) + 6):
            i = y * w + x
            if img.a[i] <= 0:
                continue
            d = sd_box(x + 0.5, y + 0.5, cx, (gy0 + gy1) / 2, (gx1 - gx0) / 2, (gy1 - gy0) / 2)
            img.lighten(i, AMBER, 0.35 * math.exp(-(max(0.0, d + 1.5) / 2.0) ** 2))
    # Stood LANTERN_DROP rows lower, so its foot (and its shadow) ends a few rows above the file's bottom.
    k = LANTERN_DROP * w
    for ch in (img.r, img.g, img.b, img.a):
        ch[:] = [0.0] * k + ch[:-k]
    return img.save("lantern.png")


# The corners, 64 x 64 each (drawn 44): brass ship's corner plates, L-shaped, an arm along each edge from the corner,
# its end rounded, a rivet at each end and one at the elbow, a small wave engraved along each arm. Drawn in corner space
# (u, v from the corner along its edges, symmetrical about the diagonal) and evaluated where each corner's pixels land,
# so each is lit from the top left; the engraving's lit and shaded walls are placed in the file's own space too.
CORNER_ARM = (1.0, 52.0, 1.0, 11.5)


def corner_brass():
    brass = Metal()
    u0, u1, v0, v1 = CORNER_ARM
    cu, cv, hu, hv = (u0 + u1) / 2, (v0 + v1) / 2, (u1 - u0) / 2, (v1 - v0) / 2
    brass.shape(lambda x, y: min(sd_box(x, y, cu, cv, hu, hv, 4.5), sd_box(x, y, cv, cu, hv, hu, 4.5)),
                (0, 0, u1, u1), bevel=1.8, top=1.2)
    for at in ((46.5, 6.25), (6.25, 46.5), (6.25, 6.25)):
        brass.dome(at[0], at[1], 2.1, 1.0)
    brass.build(64, 64)
    lines = Lines(margin=4)
    wave = [(u, 6.25 + 1.6 * math.sin(TAU * (u - 15.0) / 12.0)) for u in [15.0 + 0.5 * i for i in range(51)]]
    lines.add(wave)
    lines.add([(v, u) for u, v in wave])
    lines.build(64, 64)
    return brass, lines


def corners():
    s = 64
    brass, lines = corner_brass()
    for name, fx, fy in (("corner_tl.png", False, False), ("corner_tr.png", True, False),
                         ("corner_bl.png", False, True), ("corner_br.png", True, True)):
        img = Image(s, s)

        def mapping(x, y, fx=fx, fy=fy):
            return (s - x if fx else x), (s - y if fy else y)

        brass.draw(img, BRASS, shade=0.55, offset=(1.0, 1.4), blur=0.9, spec=0.5, gloss=22, mapping=mapping)
        # The engraving: a fine groove, its upper left wall in shadow, its lower right wall catching the light.
        for y in range(s):
            for x in range(s):
                i = y * s + x
                if img.a[i] <= 0.5:
                    continue
                X, Y = x + 0.5, y + 0.5
                core = cover(lines.dist(*mapping(X, Y)) - 0.45, 0.7)
                lit = cover(lines.dist(*mapping(X - 0.8, Y - 0.8)) - 0.45, 0.7)
                dark = cover(lines.dist(*mapping(X + 0.8, Y + 0.8)) - 0.45, 0.7)
                img.darken(i, 0.6 * core + 0.25 * dark * (1 - core))
                img.lighten(i, (1.0, 0.93, 0.7), 0.35 * lit * (1 - core))
        img.save(name)


# --- Controls -------------------------------------------------------------------------------------------------------

def plate(material, outer, w=128, h=32, bevel=2.4, tone=None, band=None, band_w=2.4, nails=(), glow=0.0,
          dark_bevel=0.3):
    """A plate: outer(x, y) its signed distance, bevelled over bevel to a flat face lit from the top left; tone(x, y)
    its grain; band: a brass rim band_w wide inside its edge; nails: brass domes; glow: a warm lantern light over its
    face. With a tone of y alone, a column's look depends only on the row where the outline is straight."""
    img = Image(w, h)
    m = Metal()
    m.shape(outer, (0, 0, w, h), bevel=bevel, top=1.4, z=0.0)
    m.build(w, h)
    m.draw(img, material, shade=0, spec=0.25, gloss=18, tone=tone)
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if img.a[i] <= 0:
                continue
            d = -outer(x + 0.5, y + 0.5)
            img.darken(i, dark_bevel * math.exp(-((d - bevel) / 0.6) ** 2))
            if glow:
                img.lighten(i, AMBER, glow * smoothstep(2.0, 9.0, d) * (0.55 + 0.45 * math.exp(-((y + 0.5 - 13) / 9) ** 2)))
    if band:
        b = Metal()
        b.shape(lambda x, y: max(outer(x, y), -(outer(x, y) + band_w)), (0, 0, w, h), bevel=0.9, top=0.9, z=0.3)
        b.build(w, h)
        b.draw(img, BRASS, shade=0.35, offset=(0.5, 0.8), blur=0.6, spec=0.5, gloss=22)
    if nails:
        b = Metal()
        for x, y in nails:
            b.dome(x, y, 2.3, 0.8)
        b.build(w, h)
        b.draw(img, BRASS, shade=0.5, offset=(0.7, 1.0), blur=0.7, spec=0.55, gloss=22)
    return img


def tab_outer(x, y):
    # A plank with rounded corners, attached past the right edge.
    return sd_box(x, y, 75.0, 16.0, 74.5, 15.5, 4.0)


def tabs():
    grain = wood_tone(2501, 16, 16, 8, 2, 0.07)
    plate(TIMBER, tab_outer, tone=lambda x, y: grain(x, y) - 0.08 * (y - 16) / 16,
          nails=((10.0, 16.0), (118.0, 16.0))).save("tab.png")
    plate(TIMBER_WARM, tab_outer, tone=lambda x, y: grain(x, y) - 0.08 * (y - 16) / 16, band=True, band_w=2.4,
          nails=((11.0, 16.0), (117.0, 16.0)), glow=0.12).save("tab_selected.png")


def button_outer(x, y):
    return sd_box(x, y, 64.0, 16.0, 63.5, 15.5, 4.0)


def buttons():
    def stripes(y):
        # A timber grain that runs straight along: a function of the row alone, so the middle stretches.
        return -0.09 * (y - 16) / 16 + 0.035 * math.sin(y * 1.9) + 0.02 * math.sin(y * 4.3 + 1.0)

    plate(TIMBER, button_outer, tone=lambda x, y: stripes(y), dark_bevel=0.45).save("button_plain.png")
    plate(NAVY_LACQUER, button_outer, tone=lambda x, y: -0.1 * (y - 16) / 16, band=True).save("button.png")
    plate(RED_LACQUER, button_outer, tone=lambda x, y: -0.1 * (y - 16) / 16, band=True).save("button_danger.png")


# --- The sail -------------------------------------------------------------------------------------------------------

# The canvas, 256 x 256, tiled both ways, nearly opaque: cream sail cloth in vertical panels, a flat-felled seam every
# 64 (at 32 + 64k, off the wrap: a band of doubled cloth, its overlapping edge casting a fine shadow to the right, two
# rows of stitches), a fine basket weave with slubbed threads, faint weathering stains.

def canvas():
    s = 256
    img = Image(s, s)
    slub_x = Noise(3101, 128, 2)
    slub_y = Noise(3102, 128, 2)
    stain = Noise(3103, 4, 4)
    tone = Noise(3104, 8, 8)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            weave = math.sin(TAU * X / 4) * math.sin(TAU * Y / 4)
            t = (0.025 * weave + 0.03 * slub_x.at(X / 2, 0.5) + 0.03 * slub_y.at(Y / 2, 0.5)
                 + 0.03 * tone.fbm(X / 32, Y / 32, 2))
            col = tuple(c * (1 + t) for c in CANVAS)
            st = stain.fbm(X / 64, Y / 64, 3)
            col = mix(col, (0.62, 0.55, 0.40), 0.16 * smoothstep(0.2, 0.65, st))
            # The seam: the doubled band from xs - 3 to xs + 3, its edge at xs + 3 overlapping the next panel.
            u = wrap_d(X - 32, 64)
            if -3.5 < u < 6.0:
                band = cover(abs(u) - 3.0, 0.8)
                col = mix(col, tuple(c * 0.94 for c in col), band)
                col = mix(col, tuple(c * 1.05 for c in col), band * math.exp(-((u + 2.6) / 0.8) ** 2))
                col = mix(col, (0.45, 0.4, 0.3), 0.45 * math.exp(-((u - 3.6) / 0.9) ** 2))
                for sx in (-1.6, 1.6):
                    on = 1.0 if ((Y + 1.0) % 4.0) < 2.6 else 0.0
                    col = mix(col, (0.55, 0.49, 0.37), 0.6 * on * cover(abs(u - sx) - 0.35, 0.6))
            img.over(y * s + x, col, 0.96)
    return img.save("canvas.png")


# The yard, 256 x 32, repeating along (drawn about 22 tall): a round timber spar 18 thick across the middle, shaded as
# a cylinder, a grain along it; a rope gasket binding it every 64 (at 32 + 64k): a few turns of hemp a little proud of
# the spar, casting a soft shadow on it. Transparent above and below.
YARD_R, GASKET_R, GASKET_HW = 9.0, 10.3, 4.5


def yard():
    w, h = 256, 32
    img = Image(w, h)
    cy = h / 2
    gr = Noise(3201, 32, 16)

    def spar(x, y):
        dy = y - cy
        c = cover(abs(dy) - YARD_R)
        if c <= 0:
            return 0.0, 0.0, 0.0
        q = min(0.999, abs(dy) / YARD_R)
        return c, YARD_R * math.sqrt(1 - q * q), 0.0

    relief(img, (0, 0, w, h), spar, TIMBER, depth=0.6, gain=0.9, spec=0.15, gloss=14, cavity=0.0,
           tone=lambda x, y: 0.1 + 0.07 * gr.fbm(x / 8, y / 2, 3))

    def gasket_cov(x, y):
        return cover(abs(wrap_d(x - 32, 64)) - GASKET_HW, 0.8) * cover(abs(y - cy) - GASKET_R, 0.8)

    shadow(img, (0, 0, w, h), gasket_cov, offset=(1.0, 1.2), blur=1.0, strength=0.55, clip=True)

    def gasket(x, y):
        c = gasket_cov(x, y)
        if c <= 0:
            return 0.0, 0.0, 0.0
        dy = y - cy
        q = min(0.999, abs(dy) / GASKET_R)
        u = wrap_d(x - 32, 64) + 0.28 * dy
        f = (u / 2.25) % 1.0
        bul = math.sqrt(max(0.0, 1 - (2 * f - 1) ** 2))
        rim = math.sqrt(1 - q * q)
        return c, GASKET_R * rim + 0.9 * bul * rim, (1 - bul) ** 4

    relief(img, (0, 0, w, h), gasket, HEMP, depth=1.0, gain=1.15, spec=0.1, gloss=10, cavity=0.8)
    return img.save("yard.png")


# --- The sea --------------------------------------------------------------------------------------------------------

# The wave, 256 x 128, repeating along: the breaking crest of a big wave from the front. From the top: spray and foam
# (its alpha falling away upward, broken and bubbly, fine flecks above, all gone by the top row), a ragged curling
# white lip along a wandering line, the shadow under the curl, then the face, bright sea teal where the light comes
# through below the lip and darkening downward, foam lacing down it; the rows from WAVE_DEEP on are opaque DEEP, to
# meet the sea behind it.
WAVE_DEEP = 108


def wave():
    w, h = 256, 128
    img = Image(w, h)
    lipn = Noise(2901, 16, 4)
    foamn = Noise(2902, 64, 32)
    lace = Noise(2903, 32, 8)
    fleck = Noise(2904, 128, 64)
    face = [(0.0, (0.30, 0.66, 0.66)), (0.2, TEAL), (0.55, (0.10, 0.30, 0.38)), (1.0, DEEP)]
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            i = y * w + x
            if y >= WAVE_DEEP:
                img.over(i, DEEP, 1.0)
                continue
            lip = 46.0 + 5.5 * lipn.fbm(X / 16, 0.5, 3)
            dy = Y - lip
            tex = 0.5 + 0.5 * foamn.fbm(X / 4, Y / 4, 3)
            if dy < 0:
                near = smoothstep(-10.0, -1.0, dy + 4.0 * (tex - 0.5))
                fall = math.exp(dy / 12.0)
                a = clamp(near + fall * (0.15 + 0.85 * smoothstep(0.35, 0.75, tex)))
                fl = 0.5 + 0.5 * fleck.fbm(X / 2, Y / 2, 2)
                a = max(a, 0.8 * smoothstep(0.72, 0.85, fl) * math.exp(dy / 26.0))
                col = mix((0.70, 0.82, 0.86), FOAM, clamp(0.4 + 0.6 * tex - 0.2 * (1 - near)))
                # Nothing reaches the top edge: the spray fades out over the top rows.
                img.over(i, col, a * smoothstep(0.0, 8.0, Y))
                continue
            t = clamp((dy - 10.0) / (WAVE_DEEP - 4 - lip - 10.0))
            col = ramp(face, t)
            col = tuple(c * (1 - 0.5 * math.exp(-((dy - 11.5) / 3.0) ** 2)) for c in col)
            lc = 0.5 + 0.5 * lace.fbm(X / 8, Y / 16, 3)
            col = mix(col, (0.62, 0.80, 0.82), 0.45 * smoothstep(0.55, 0.8, lc)
                      * (1 - smoothstep(lip + 14, WAVE_DEEP - 10, Y)) * smoothstep(13.0, 18.0, dy))
            # The lip: white, curling over (lit along its top, shading toward the curl's underside).
            white = 1 - smoothstep(6.0, 10.0, dy + 3.0 * (tex - 0.5))
            col = mix(col, mix((0.66, 0.80, 0.86), FOAM, clamp(1.3 - dy / 7)), white)
            img.over(i, col, 1.0)
    return img.save("wave.png")


# The sea, 256 x 256, tiled both ways, translucent (alpha 0.85): deep water seen through, navy wandering to sea teal,
# soft caustic ripples (the edges of two warped repeating cell grids) lighter over it.
SEA_ALPHA = 0.85


def sea():
    s = 256
    img = Image(s, s)
    c1 = Cells(3001, s, 8, 0.9)
    c2 = Cells(3002, s, 5, 0.9)
    warp = Noise(3003, 8, 8)
    tone = Noise(3004, 4, 4)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            wx = 6.0 * warp.fbm(X / 32, Y / 32, 2)
            wy = 6.0 * warp.fbm(X / 32 + 4, Y / 32 + 4, 2)
            e1, _, _ = c1.near((X + wx) % s, (Y + wy) % s)
            e2, _, _ = c2.near((X - wy) % s, (Y + wx) % s)
            caustic = 0.65 * math.exp(-(e1 / 2.0) ** 2) + 0.35 * math.exp(-(e2 / 3.0) ** 2)
            t = 0.5 + 0.5 * tone.fbm(X / 64, Y / 64, 3)
            col = mix(NAVY, TEAL, 0.15 + 0.5 * t)
            col = mix(col, (0.42, 0.74, 0.78), 0.35 * clamp(caustic))
            img.over(y * s + x, col, SEA_ALPHA)
    return img.save("sea.png")


# --- Light (white, the shape in the alpha) --------------------------------------------------------------------------

def glow():
    s = 128
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 64, y + 0.5 - 64)
            img.a[y * s + x] = math.exp(-(d / 26.0) ** 2) * (1 - smoothstep(52.0, 62.0, d))
    return img.save("glow.png")


# The sigil, 128 x 128: a tidesage's sigil in fine line art: three concentric ring bands, each between two circles, of
# running waves curling round it (the scroll of the crown bent into a ring, more waves in the outer bands), round a
# small spiral at the middle.
SIGIL_BANDS = ((17.0, 29.0), (32.0, 44.0), (47.0, 59.0))


def sigil():
    s = 128
    c = 64.0
    img = white(s, s)
    lines = Lines(margin=3)
    for r_in, r_out in SIGIL_BANDS:
        k = (r_out - r_in) / 17.5
        n = max(5, int(round(TAU * (r_in + r_out) / 2 / (32 * k))))
        L = 32.0 * n

        def bend(pts):
            out = []
            for u, v in pts:
                th = u / L * TAU - math.pi / 2
                r = r_out - (v - 3.0) * k
                out.append((c + r * math.cos(th), c + r * math.sin(th)))
            return out

        for j in range(n):
            for pl in scroll_wave(14.0 + 32 * j, 11.5, n=40):
                lines.add(bend(pl))
        for r in (r_in, r_out):
            lines.add(circle_pts(c, c, r, n=180))
    sp = []
    for i in range(121):
        t = i / 120
        th = TAU * 2.25 * t
        r = 1.0 + 11.0 * t
        sp.append((c + r * math.cos(th), c + r * math.sin(th)))
    lines.add(sp)
    lines.build(s, s)
    for y in range(s):
        for x in range(s):
            d = lines.dist(x + 0.5, y + 0.5)
            img.a[y * s + x] = cover(d - 0.6, 1.0)
    return img.save("sigil.png")


def spray():
    s = 32
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 16, (y + 0.5 - 16.5) * 0.9)
            a = 0.75 * math.exp(-(d / 6.0) ** 2) + 0.25 * math.exp(-(d / 2.4) ** 2)
            img.a[y * s + x] = a * (1 - smoothstep(11.0, 15.0, d))
    return img.save("spray.png")


def wind():
    w, h = 128, 16
    img = white(w, h)
    for y in range(h):
        for x in range(w):
            u = (x + 0.5) / w
            env = math.sin(math.pi * u) ** 1.6
            hw = 0.5 + 1.6 * env
            a = env * math.exp(-((y + 0.5 - 8.0) / hw) ** 2)
            img.a[y * w + x] = a * (1 - smoothstep(6.0, 7.5, abs(y + 0.5 - 8.0)))
    return img.save("wind.png")


# The foam, 64 x 64, repeating across: the foam along a falling water line, its top row at the surface (alpha 1),
# falling off down it over a wavy depth, broken into bubbles (holes with bright rims) and a frothy texture.

def foam():
    s = 64
    img = white(s, s)
    depth = Noise(3401, 8, 2)
    froth = Noise(3402, 16, 16)
    bubbles = Cells(3403, s, 8, 0.9)
    rng = random.Random(3404)
    sizes = [rng.uniform(1.2, 2.6) for _ in range(64)]
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            L = 34.0 + 9.0 * depth.fbm(X / 8, 0.5, 2)
            body_ = 1 - smoothstep(0.15 * L, L, Y)
            tex = 0.5 + 0.5 * froth.fbm(X / 4, Y / 4, 3)
            a = body_ * (0.45 + 0.55 * smoothstep(0.25, 0.7, tex))
            _, cid, (px, py) = bubbles.near(X, Y * 1.0)
            d = math.hypot(X - px, Y - py)
            r = sizes[cid] * (0.6 + 0.6 * body_)
            hole = cover(d - r * 0.7, 0.8)
            ring = math.exp(-((d - r) / 0.6) ** 2)
            a = a * (1 - 0.75 * hole * smoothstep(3.0, 8.0, Y)) + 0.5 * ring * body_
            if y < 2:
                a = 1.0
            img.a[y * s + x] = clamp(a)
    return img.save("foam.png")


def bubble():
    s = 32
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            d = math.hypot(X - 16, Y - 16)
            a = 0.85 * math.exp(-((d - 10.0) / 1.1) ** 2) + 0.12 * (1 - smoothstep(9.0, 10.5, d))
            a += math.exp(-(math.hypot(X - 11.5, Y - 11.5) / 2.0) ** 2)
            a += 0.4 * math.exp(-((d - 8.6) / 0.8) ** 2) * clamp(-(X - 16 + Y - 16) / 12)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(12.5, 14.0, d))
    return img.save("bubble.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "rope.png": (32, 256), "crown.png": (128, 32), "trim.png": (128, 16),
         "crest.png": (128, 128), "lantern.png": (64, 128), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64),
         "corner_bl.png": (64, 64), "corner_br.png": (64, 64), "tab.png": (128, 32), "tab_selected.png": (128, 32),
         "button_plain.png": (128, 32), "button.png": (128, 32), "button_danger.png": (128, 32),
         "canvas.png": (256, 256), "yard.png": (256, 32), "wave.png": (256, 128), "sea.png": (256, 256),
         "glow.png": (128, 128), "sigil.png": (128, 128), "spray.png": (32, 32), "wind.png": (128, 16),
         "foam.png": (64, 64), "bubble.png": (32, 32)}


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("rope.png", (False,)), ("crown.png", (True,)),
                       ("trim.png", (True,)), ("yard.png", (True,)), ("wave.png", (True,)),
                       ("canvas.png", (True, False)), ("sea.png", (True, False)), ("foam.png", (True,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "lantern.png", "glow.png", "sigil.png", "spray.png", "wind.png", "bubble.png"):
        ok &= check_edges(name)
    ok &= check_edges("crown.png", ("left", "right", "top"))
    ok &= check_edges("trim.png", ("left", "right", "top", "bottom"))
    ok &= check_edges("yard.png", ("left", "right"))
    ok &= check_edges("wave.png", ("left", "right", "bottom"))
    ok &= check_edges("foam.png", ("left", "right", "top"))
    ok &= check_edges("rope.png", ("top", "bottom"))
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
    # The wave's bottom rows: opaque DEEP.
    w, h, px = read_rgba("wave.png")
    bottom = px[(h - 1) * w:]
    want = tuple(int(round(c * 255)) for c in DEEP)
    good = all(p[3] == 255 and max(abs(p[c] - want[c]) for c in range(3)) <= 1 for p in bottom)
    print("  wave bottom row alpha %d..%d, colour %s (want %s)%s" % (
        min(p[3] for p in bottom), max(p[3] for p in bottom), sorted(set(p[:3] for p in bottom)), want,
        "" if good else "  <-- FAILS"))
    ok &= good
    # The sea's alpha.
    w, h, px = read_rgba("sea.png")
    al = [p[3] for p in px]
    good = all(abs(a / 255 - SEA_ALPHA) < 0.03 for a in al)
    print("  sea alpha %d..%d (%.3f..%.3f)%s" % (min(al), max(al), min(al) / 255, max(al) / 255,
                                                "" if good else "  <-- FAILS"))
    ok &= good
    # The rope's sides clear, the canvas nearly opaque, the foam's top row solid.
    w, h, px = read_rgba("rope.png")
    cols = [x for x in range(w) if any(px[y * w + x][3] > 0 for y in range(h))]
    print("  rope drawn in columns %d..%d (%d wide)" % (cols[0], cols[-1], len(cols)))
    w, h, px = read_rgba("canvas.png")
    al = [p[3] for p in px]
    good = min(al) >= 230
    print("  canvas alpha %d..%d%s" % (min(al), max(al), "" if good else "  <-- FAILS"))
    ok &= good
    w, h, px = read_rgba("foam.png")
    good = all(px[x][3] == 255 for x in range(w))
    print("  foam top row alpha %d..%d%s" % (min(px[x][3] for x in range(w)), max(px[x][3] for x in range(w)),
                                             "" if good else "  <-- FAILS"))
    ok &= good
    for name in ("tab.png", "tab_selected.png", "button_plain.png", "button.png", "button_danger.png"):
        col, lum, cov = stats(name)
        good = lum < 0.3 and cov > 0.9
        print("  plate %-17s mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
            name, col[0], col[1], col[2], lum, cov, "" if good else "  <-- FAILS"))
        ok &= good
    for name in ("crest.png", "lantern.png", "glow.png", "sigil.png", "spray.png", "wind.png", "foam.png",
                 "bubble.png"):
        col, lum, cov = stats(name)
        print("  cover %-17s %.3f, mean (%.2f, %.2f, %.2f)" % (name, cov, col[0], col[1], col[2]))
    return ok


PREVIEWS = ["crest.png", "lantern.png", "corner_tl.png", "corner_tr.png", "corner_bl.png", "corner_br.png",
            "sigil.png"]

MAKERS = [body, rope, crown, trim, crest, lantern, corners, tabs, buttons, canvas, yard, wave, sea, glow, sigil, spray,
          wind, foam, bubble]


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
