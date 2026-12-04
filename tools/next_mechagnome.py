#!/usr/bin/env python3
# Makes the Races - Mechagnome theme's art (a BetterBags Next theme): Mechagon Island, Mechagon City and Rustbolt; scrap
# metal, augmentations, "metallic plates and screws, marked by runic tracks of light" (warcraft.wiki.gg, Mechagnome).
# Patchwork scrap plating for the body (steel panels of their own tones, brushed, a few warm with old rust, welded and
# riveted, two copper patches, faint etched tracks); a ribbed cable conduit with a channel of blue light down the inner
# side; a riveted girder along the top, vents and amber indicator lights in it; a track of steel links along the bottom;
# the theme's own emblem (a bronze hex nut round an augmented eye: a lens with blue rings of light, the crosshair of
# Combat Analysis cut into the nut); a radar scanner and a power cell for the feather; steel corner brackets; steel tabs
# (the chosen one copper-rimmed with a strip of blue light) and buttons (steel, blue anodized, warning orange). The boot:
# a scan line, a blueprint wireframe, HUD brackets, a segmented loading bar, data bits. The scrapping: a plate's lit cut
# line, hex bolts, an arm's strut and claw, a toothed rail, the compactor's bin and rams, the crushed cube. Light (glow,
# scanner, spark, scan, wireframe, bracket, bar, bit, seam) is white, its shape in the alpha, so the theme tints it;
# everything else is in its own colours. The palette is inferred: the wiki names the materials, not colours. Lit from the
# top left: metal is one height field of bars, bevelled shapes and domes, coverage supersampled 4 x 4 at the edges, and
# shaded. Every random source is seeded: runs are byte-identical. Standard library only; the shared drawing helpers
# (PNG, height fields, checks) are tools/next_kultiran.py's, copied. Run from the addon's root:
#   python3 tools/next_mechagnome.py              (everything, then the checks)
#   python3 tools/next_mechagnome.py body crest   (only those)
#   python3 tools/next_mechagnome.py preview      (ASCII previews of the shapes, from the files written)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Mechagnome")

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
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55. The palette is inferred (the wiki names scrap metal,
# copper and glowing blue tracks of light, not colours): graphite steel, bronze-copper, electric blue, amber warnings.

BODY_MEAN = (0.085, 0.09, 0.1)
STEEL = [(0.0, (0.02, 0.022, 0.026)), (0.3, (0.12, 0.13, 0.145)), (0.55, (0.36, 0.38, 0.41)),
         (0.8, (0.62, 0.65, 0.69)), (1.0, (0.9, 0.92, 0.95))]
DARK_STEEL = [(0.0, (0.012, 0.013, 0.016)), (0.3, (0.05, 0.055, 0.064)), (0.55, (0.13, 0.14, 0.155)),
              (0.8, (0.27, 0.29, 0.32)), (1.0, (0.5, 0.53, 0.57))]
COPPER = [(0.0, (0.07, 0.03, 0.015)), (0.3, (0.3, 0.14, 0.06)), (0.55, (0.66, 0.36, 0.18)),
          (0.8, (0.88, 0.6, 0.38)), (1.0, (1.0, 0.86, 0.7))]
# The plates' face (tabs, the plain button): steel a shade darker than STEEL, so text reads on it.
PLATE_STEEL = [(0.0, (0.015, 0.016, 0.02)), (0.3, (0.07, 0.075, 0.085)), (0.55, (0.17, 0.18, 0.2)),
               (0.8, (0.32, 0.34, 0.37)), (1.0, (0.55, 0.58, 0.62))]
ANODIZED = [(0.0, (0.01, 0.02, 0.04)), (0.3, (0.04, 0.09, 0.17)), (0.55, (0.1, 0.22, 0.38)),
            (0.8, (0.24, 0.42, 0.62)), (1.0, (0.55, 0.72, 0.9))]
WARNING = [(0.0, (0.05, 0.015, 0.005)), (0.3, (0.2, 0.06, 0.02)), (0.55, (0.5, 0.16, 0.06)),
           (0.8, (0.75, 0.32, 0.14)), (1.0, (0.95, 0.6, 0.38))]
# BRASS and SHADE are what the shared helpers default to; bronze here.
BRASS = COPPER
SHADE = (0.008, 0.009, 0.012)
BLUE = (0.35, 0.72, 1.0)
AMBER = (1.0, 0.7, 0.22)
COPPER_FLAT = (0.6, 0.33, 0.17)
RUST = (0.2, 0.1, 0.06)


def steel_grain(seed, along_x=True, amount=0.05):
    """Brushed steel: fine streaks along x (or y), repeating over 256."""
    n = Noise(seed, 8, 128) if along_x else Noise(seed, 128, 8)

    def tone(x, y):
        return amount * (n.fbm(x / 32, y / 2, 2) if along_x else n.fbm(x / 2, y / 32, 2))

    return tone


# --- Resting art ----------------------------------------------------------------------------------------------------

# The body, 256 x 256, opaque, tiled both ways: patchwork scrap plating. Four rows of steel panels (64, 48, 80 and 64
# tall, their seams off the wrap), each row cut into three panels at its own places; each panel its own tone (a few
# warmer with old rust), brushed along or across, its edges eased (lit from the top left); the seams dark grooves, two of
# them welded instead (a rippled bead); a rivet near each panel's corners; two patches of copper riveted over the steel;
# faint etched circuit tracks. Every noise repeats over 256; the whole is rescaled so it averages BODY_MEAN.
ROW_TOPS = (10, 74, 122, 202)
ROW_CUTS = ((20, 116, 188), (60, 150, 230), (2, 90, 170), (40, 128, 210))
WELDS = {(0, 116), (2, 170)}
PATCHES = ((30, 26, 34, 22), (150, 150, 28, 30))


def row_of(Y):
    """Row index and how far down it a y (0..256, wrapped) is, and the row's height."""
    Yw = (Y - ROW_TOPS[0]) % 256
    tops = [t - ROW_TOPS[0] for t in ROW_TOPS] + [256]
    for r in range(4):
        if Yw < tops[r + 1]:
            return r, Yw - tops[r], tops[r + 1] - tops[r]
    return 3, Yw - tops[3], 256 - tops[3]


def body():
    s = 256
    n = s * s
    rng = random.Random(4101)
    tones = {(r, k): (rng.uniform(-1, 1), rng.random() < 0.3, rng.random() < 0.5) for r in range(4) for k in range(3)}
    grain_x = Noise(4102, 8, 128)
    grain_y = Noise(4103, 128, 8)
    weather = Noise(4104, 4, 4)
    traces = Lines(margin=3)
    trng = random.Random(4105)
    for _ in range(7):
        x, y = trng.uniform(0, s), trng.uniform(0, s)
        pts = [(x, y)]
        for _ in range(5):
            if trng.random() < 0.5:
                x += trng.choice((-1, 1)) * trng.uniform(10, 34)
            else:
                y += trng.choice((-1, 1)) * trng.uniform(10, 34)
            pts.append((x, y))
        traces.add_tiled(pts, s, s)
    traces.build(s, s)
    rivets = []
    for r in range(4):
        top = ROW_TOPS[r]
        bottom = ROW_TOPS[r + 1] if r < 3 else ROW_TOPS[0] + 256
        for c in ROW_CUTS[r]:
            for dx in (6.0, -6.0):
                for y in (top + 6.0, bottom - 6.0):
                    rivets.append(((c + dx) % s, y % s))
    for px_, py_, pw, ph in PATCHES:
        for fx in (0.0, 1.0):
            for fy in (0.0, 1.0):
                rivets.append((px_ + 3 + fx * (pw - 6), py_ + 3 + fy * (ph - 6)))
    H = [0.0] * n
    info = [None] * n
    for y in range(s):
        Y = y + 0.5
        r, v, rh = row_of(Y)
        for x in range(s):
            X = x + 0.5
            cuts = ROW_CUTS[r]
            k = sum(1 for c in cuts if X >= c) % 3
            dc, near_c = min((abs(wrap_d(X - c, s)), c) for c in cuts)
            dv = min(v, rh - v)
            weld_x = (r, near_c) in WELDS
            _, horiz, _ = tones[(r, k)]
            g = grain_x.fbm(X / 32, Y / 2, 2) if horiz else grain_y.fbm(X / 2, Y / 32, 2)
            ease = smoothstep(0.0, 2.6, dv) * (1.0 if weld_x else smoothstep(0.0, 2.6, dc))
            h = 1.2 * ease + 0.03 * g
            if weld_x:
                h += 1.1 * math.exp(-(dc / 1.7) ** 2) * (0.75 + 0.25 * math.sin(Y * 1.9))
            in_patch = None
            for pi, (px_, py_, pw, ph) in enumerate(PATCHES):
                ddx, ddy = X - px_, Y - py_
                if -1 < ddx < pw + 1 and -1 < ddy < ph + 1:
                    e = min(ddx, pw - ddx, ddy, ph - ddy)
                    h += 0.9 * smoothstep(-0.5, 1.6, e)
                    if e > -0.3:
                        in_patch = pi
            H[y * s + x] = h
            info[y * s + x] = (r, k, dv, dc, weld_x, g, in_patch)
    base = [None] * n
    for y in range(s):
        for x in range(s):
            i = y * s + x
            r, k, dv, dc, weld_x, g, in_patch = info[i]
            X, Y = x + 0.5, y + 0.5
            gx = (H[y * s + (x + 1) % s] - H[y * s + (x - 1) % s]) * 0.5
            gy = (H[((y + 1) % s) * s + x] - H[((y - 1) % s) * s + x]) * 0.5
            nx, ny = -gx, -gy
            ln = math.sqrt(nx * nx + ny * ny + 1.0)
            diff = (nx * LIGHT[0] + ny * LIGHT[1] + LIGHT[2]) / ln
            tone, rusty, _ = tones[(r, k)]
            t = 0.1 * tone + 0.07 * weather.fbm(X / 64, Y / 64, 3) + 0.3 * g
            kk = (1 + t) * (1 + (diff - LIGHT[2]) * 1.2)
            col = tuple(c * kk for c in BODY_MEAN)
            if rusty:
                col = mix(col, tuple(c * kk for c in RUST), 0.08 + 0.1 * clamp(weather.fbm(X / 32, Y / 32, 2) + 0.3))
            if in_patch is not None:
                col = mix(col, tuple(c * kk * 0.3 for c in COPPER_FLAT), 0.55)
            # Seams: a dark groove (not where welded); etched tracks: a fine darker line.
            if not weld_x:
                col = mix(col, SHADE, cover(dc - 0.8, 0.8))
            col = mix(col, SHADE, cover(dv - 0.8, 0.8))
            col = mix(col, tuple(c * 0.55 for c in col), cover(traces.dist(X, Y) - 0.5, 0.7))
            # Rivets: a dark ring round a small dome, lit from the top left.
            for rx, ry in rivets:
                ddx, ddy = wrap_d(X - rx, s), wrap_d(Y - ry, s)
                if abs(ddx) > 3 or abs(ddy) > 3:
                    continue
                dn = math.hypot(ddx, ddy)
                lit = clamp(0.5 - 0.45 * (ddx + ddy) / 1.4)
                col = mix(col, mix((0.03, 0.033, 0.04), (0.34, 0.36, 0.4), lit), cover(dn - 1.4, 0.8))
                col = mix(col, SHADE, 0.5 * cover(abs(dn - 1.8) - 0.35, 0.7))
            base[i] = col
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / n)
        chans[c][:] = [b[c] * k for b in base]
    return img.save("body.png")


# The conduit, 32 x 256, repeating down the bag's inner side (drawn 22 wide): a ribbed steel cable sheath, segments every
# 64 rows with a raised collar between, and down its middle a channel of glowing blue light (Mechagon's "runic tracks
# of light"), brighter at each collar. Transparent at the sides.

def conduit():
    w, h = 32, 256
    img = Image(w, h)
    m = Metal()
    m.shape(lambda x, y: sd_box(x, y, 16, 128, 11, 200), (0, -80, 32, 336), bevel=3.0, top=1.6)
    for k in range(-1, 6):
        c = 32 + 64 * k
        m.shape(lambda x, y, c=c: sd_box(x, y, 16, c, 13, 3.2, 1.2), (0, c - 5, 32, c + 5), bevel=1.2, top=1.4, z=0.9)
        for sx in (7.0, 25.0):
            m.dome(sx, c, 1.5, 2.2)
    m.build(w, h)
    m.draw(img, STEEL, shade=0, spec=0.5, gloss=22, tone=steel_grain(4201, False, 0.04))
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if img.a[i] <= 0:
                continue
            X, Y = x + 0.5, y + 0.5
            collar = abs(wrap_d(Y - 32, 64))
            if collar < 4.5:
                continue
            core = math.exp(-((X - 16) / 2.2) ** 2)
            halo = math.exp(-((X - 16) / 5.0) ** 2)
            pulse = 0.8 + 0.2 * math.cos(TAU * (Y - 32) / 64)
            img.darken(i, 0.6 * cover(abs(X - 16) - 4.2, 0.8))
            img.lighten(i, BLUE, (0.5 * halo + 0.5 * core) * pulse)
            img.lighten(i, (0.85, 0.95, 1.0), 0.6 * core * pulse)
    return img.save("conduit.png")


# The crown, 128 x 32, along the top (drawn 24 tall): a riveted steel girder, a lip along its bottom; vent slots every
# 32 and a small amber indicator light between them.

def crown():
    w, h = 128, 32
    img = Image(w, h)
    m = Metal()
    m.shape(lambda x, y: sd_box(x, y, 64, 10, 90, 10), (-30, 0, 158, 20), bevel=2.2, top=1.4)
    m.shape(lambda x, y: sd_box(x, y, 64, 22, 90, 2.4, 1.0), (-30, 19, 158, 25), bevel=1.0, top=1.2, z=0.4)
    for k in range(-1, 5):
        c = 16 + 32 * k
        for dy in (4.5, 15.5):
            m.dome(c - 9, dy, 1.4, 1.6)
            m.dome(c + 9, dy, 1.4, 1.6)
        m.dome(c + 16, 10, 2.6, 1.2)
    m.tile(128)
    m.build(w, h)
    m.draw(img, DARK_STEEL, shade=0.6, offset=(0.8, 1.4), blur=0.9, spec=0.45, gloss=20,
           tone=steel_grain(4301, True, 0.05))
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if img.a[i] <= 0.5:
                continue
            X, Y = x + 0.5, y + 0.5
            u = wrap_d(X - 16, 32)
            for sy in (7.0, 11.0, 15.0):
                slot = cover(sd_box(u, Y, 0, sy, 5.0, 0.9, 0.9), 0.7)
                img.darken(i, 0.8 * slot)
            dl = math.hypot(wrap_d(X - 32, 32), Y - 10)
            img.lighten(i, AMBER, 0.9 * cover(dl - 1.6, 0.8) + 0.35 * math.exp(-(dl / 3.0) ** 2))
    return img.save("crown.png")


# The trim, 64 x 16, along the bottom (drawn 10 tall): a track of steel links, each 16 wide with a hinge pin.

def trim():
    w, h = 64, 16
    img = Image(w, h)
    m = Metal()
    for k in range(-1, 5):
        c = 8 + 16 * k
        m.shape(lambda x, y, c=c: sd_box(x, y, c, 8, 7.0, 6.0, 2.0), (c - 8, 0, c + 8, 16), bevel=1.6, top=1.3)
        m.dome(c + 8, 8, 1.6, 1.4)
    m.tile(64)
    m.build(w, h)
    m.draw(img, STEEL, shade=0.5, offset=(0.6, 1.0), blur=0.7, spec=0.45, gloss=20)
    return img.save("trim.png")


# The crest, 128 x 128: the theme's own emblem, not the game's: a bronze hex nut, a crosshair's ticks cut into its face
# (Combat Analysis), round a steel ring holding an augmented eye: a dark lens, blue rings of light in it, a bright core,
# a highlight at its top left; a screw at each corner of the nut.

def crest():
    s = 128
    c = 64.0
    img = Image(s, s)
    hexpts = [(c + 54 * math.cos(math.radians(30 + 60 * k)), c + 54 * math.sin(math.radians(30 + 60 * k)))
              for k in range(6)]
    hex_sdf, _ = convex_sdf(hexpts)
    nut = Metal()
    nut.shape(lambda x, y: max(hex_sdf(x, y), -(math.hypot(x - c, y - c) - 33)), (6, 6, 122, 122), bevel=3.0, top=2.2)
    for k in range(6):
        a = math.radians(30 + 60 * k)
        nut.dome(c + 45 * math.cos(a), c + 45 * math.sin(a), 3.0, 2.0)
    nut.build(s, s)
    nut.draw(img, COPPER, shade=0.6, offset=(1.4, 2.0), blur=1.4, spec=0.55, gloss=24)
    # The crosshair's ticks cut into the face.
    for y in range(s):
        for x in range(s):
            i = y * s + x
            if img.a[i] <= 0.5:
                continue
            X, Y = x + 0.5, y + 0.5
            d = min(sd_box(X, Y, c, c - 42, 1.2, 6), sd_box(X, Y, c, c + 42, 1.2, 6),
                    sd_box(X, Y, c - 42, c, 6, 1.2), sd_box(X, Y, c + 42, c, 6, 1.2))
            img.darken(i, 0.7 * cover(d, 0.7))
    ring = Metal()
    ring.shape(lambda x, y: abs(math.hypot(x - c, y - c) - 30) - 4.0, (20, 20, 108, 108), bevel=1.6, top=1.6, z=0.6)
    ring.build(s, s)
    ring.draw(img, STEEL, shade=0.55, offset=(1.0, 1.5), blur=1.0, spec=0.6, gloss=26)
    for y in range(s):
        for x in range(s):
            i = y * s + x
            X, Y = x + 0.5, y + 0.5
            d = math.hypot(X - c, Y - c)
            if d > 26.5:
                continue
            lens = cover(d - 26.0, 0.8)
            col = mix((0.02, 0.04, 0.07), (0.05, 0.12, 0.2), clamp(1 - d / 26))
            img.over(i, col, lens)
            rings = sum(0.6 * math.exp(-((d - rr) / 0.9) ** 2) for rr in (19.0, 13.0))
            img.lighten(i, BLUE, clamp(rings + 0.8 * math.exp(-(d / 7.0) ** 2)))
            img.lighten(i, (0.9, 0.97, 1.0), 0.9 * math.exp(-(d / 3.2) ** 2))
            hl = math.hypot(X - (c - 9), Y - (c - 10))
            img.lighten(i, (1.0, 1.0, 1.0), 0.55 * math.exp(-(hl / 3.5) ** 2))
    return img.save("crest.png")


def glow():
    s = 128
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 64, y + 0.5 - 64)
            img.a[y * s + x] = math.exp(-(d / 26.0) ** 2) * (1 - smoothstep(52.0, 62.0, d))
    return img.save("glow.png")


# The scanner, 128 x 128, light (white, its shape in the alpha; tinted blue and turned in the feather): a radar's
# rings and cross, its sweep a wedge bright at its leading edge fading over a quarter turn behind it, three blips.

def scanner():
    s = 128
    c = 64.0
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5 - c, y + 0.5 - c
            d = math.hypot(X, Y)
            if d > 62:
                continue
            a = 0.8 * cover(abs(d - 58) - 0.9, 0.8)
            a += 0.3 * sum(cover(abs(d - rr) - 0.5, 0.7) for rr in (20.0, 39.0))
            a += 0.22 * (cover(abs(X) - 0.5, 0.7) + cover(abs(Y) - 0.5, 0.7)) * (1 - smoothstep(54, 58, d))
            ang = math.atan2(Y, X) % TAU
            behind = (0.0 - ang) % TAU
            if d < 57:
                a += 0.55 * math.exp(-behind / 0.55) * smoothstep(2, 8, d)
                a += 0.5 * cover(abs(ang) * d - 0.8, 0.8) if ang < 0.2 else 0.0
            for bx, by in ((28.0, -18.0), (-14.0, 33.0), (-30.0, -26.0)):
                a += 0.9 * math.exp(-(math.hypot(X - bx, Y - by) / 2.0) ** 2)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(60.0, 62.0, d))
    return img.save("scanner.png")


# The power cell, 64 x 128 (drawn 30 x 60): a steel capsule with copper caps and a glass window down its middle, a blue
# core glowing in it, three charge marks lit beside it.

def cell():
    w, h = 64, 128
    img = Image(w, h)
    m = Metal()
    m.shape(lambda x, y: sd_box(x, y, 32, 64, 20, 54, 10), (8, 6, 56, 122), bevel=4.0, top=2.0)
    m.build(w, h)
    m.draw(img, STEEL, shade=0.55, offset=(1.2, 1.8), blur=1.2, spec=0.5, gloss=22)
    caps = Metal()
    for cy in (16.0, 112.0):
        caps.shape(lambda x, y, cy=cy: sd_box(x, y, 32, cy, 22, 7, 3), (6, cy - 9, 58, cy + 9), bevel=2.0, top=1.6,
                   z=0.8)
    caps.dome(32, 8.5, 4.0, 1.0)
    caps.build(w, h)
    caps.draw(img, COPPER, shade=0.5, offset=(0.8, 1.2), blur=0.8, spec=0.55, gloss=22)
    for y in range(h):
        for x in range(w):
            i = y * w + x
            X, Y = x + 0.5, y + 0.5
            win = sd_box(X, Y, 32, 64, 9, 38, 4)
            if win < 1.0:
                cv = cover(win, 0.8)
                img.over(i, (0.02, 0.05, 0.09), cv)
                core = math.exp(-((X - 32) / 4.5) ** 2) * (1 - smoothstep(30, 38, abs(Y - 64)))
                img.lighten(i, BLUE, cv * clamp(0.25 + 0.9 * core))
                img.lighten(i, (0.88, 0.96, 1.0), cv * 0.7 * math.exp(-((X - 32) / 1.8) ** 2) * core)
                img.lighten(i, (1, 1, 1), cv * 0.35 * math.exp(-((X - 27) / 1.0) ** 2))
            for k in range(3):
                mark = sd_box(X, Y, 50, 48 + 16 * k, 2.2, 4.5, 1.0)
                if mark < 1.0 and img.a[i] > 0.5:
                    img.over(i, mix((0.04, 0.08, 0.12), BLUE, 0.85), cover(mark, 0.7))
    return img.save("cell.png")


# A small bag's corners, 64 x 64: a steel angle bracket held by three screws, drawn for each corner (its height read
# where it lands, so each is lit from the top left).

def corners():
    s = 64
    m = Metal()
    m.shape(lambda x, y: min(sd_box(x, y, 27, 8.5, 25, 7, 3.0), sd_box(x, y, 8.5, 27, 7, 25, 3.0)), (0, 0, 54, 54),
            bevel=1.8, top=1.4)
    for at in ((8.5, 8.5), (44.0, 8.5), (8.5, 44.0)):
        m.dome(at[0], at[1], 2.4, 1.2)
    m.build(s, s)
    for name, fx, fy in (("corner_tl.png", False, False), ("corner_tr.png", True, False),
                         ("corner_bl.png", False, True), ("corner_br.png", True, True)):
        img = Image(s, s)

        def mapping(x, y, fx=fx, fy=fy):
            return (s - x if fx else x), (s - y if fy else y)

        m.draw(img, STEEL, shade=0.55, offset=(1.0, 1.4), blur=0.9, spec=0.5, gloss=22, mapping=mapping)
        # A slot in each screw, the same way whatever the corner.
        for y in range(s):
            for x in range(s):
                i = y * s + x
                if img.a[i] <= 0.5:
                    continue
                X, Y = mapping(x + 0.5, y + 0.5)
                for ax, ay in ((8.5, 8.5), (44.0, 8.5), (8.5, 44.0)):
                    if abs(X - ax) < 3 and abs(Y - ay) < 3:
                        img.darken(i, 0.7 * cover(sd_segment(X, Y, ax - 1.6, ay + 1.6, ax + 1.6, ay - 1.6) - 0.45, 0.6))
        img.save(name)


# --- Controls -------------------------------------------------------------------------------------------------------

def plate(material, outer, w=128, h=32, bevel=2.4, tone=None, band=None, band_w=2.2, band_material=None, screws=(),
          light=None, dark_bevel=0.3):
    """A plate: outer(x, y) its signed distance, bevelled over bevel to a flat face lit from the top left; tone(x, y)
    its grain; band: a rim band_w wide inside its edge in band_material; screws: little domes; light: a colour lit along
    its bottom edge (a strip of light). With a tone of y alone, a column's look depends only on the row where the
    outline is straight."""
    img = Image(w, h)
    m = Metal()
    m.shape(outer, (0, 0, w, h), bevel=bevel, top=1.4, z=0.0)
    m.build(w, h)
    m.draw(img, material, shade=0, spec=0.3, gloss=18, tone=tone)
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if img.a[i] <= 0:
                continue
            d = -outer(x + 0.5, y + 0.5)
            img.darken(i, dark_bevel * math.exp(-((d - bevel) / 0.6) ** 2))
    if band:
        b = Metal()
        b.shape(lambda x, y: max(outer(x, y), -(outer(x, y) + band_w)), (0, 0, w, h), bevel=0.9, top=0.9, z=0.3)
        b.build(w, h)
        b.draw(img, band_material or COPPER, shade=0.35, offset=(0.5, 0.8), blur=0.6, spec=0.5, gloss=22)
    if screws:
        b = Metal()
        for x, y in screws:
            b.dome(x, y, 2.1, 0.8)
        b.build(w, h)
        b.draw(img, STEEL, shade=0.5, offset=(0.6, 0.9), blur=0.6, spec=0.55, gloss=22)
    if light:
        for y in range(h):
            for x in range(w):
                i = y * w + x
                if img.a[i] <= 0.5:
                    continue
                img.lighten(i, light, 0.85 * math.exp(-((y + 0.5 - (h - 6.5)) / 1.3) ** 2)
                            * smoothstep(8, 16, x + 0.5) * smoothstep(8, 16, w - x - 0.5))
    return img


def tab_outer(x, y):
    # A plate with clipped corners, attached past the right edge.
    return max(sd_box(x, y, 75.0, 16.0, 74.5, 15.5, 1.0), (abs(x - 75.0) + abs(y - 16.0)) / math.sqrt(2) - 76.0)


def tabs():
    grain = steel_grain(4501, True, 0.05)
    plate(PLATE_STEEL, tab_outer, tone=lambda x, y: grain(x, y) - 0.08 * (y - 16) / 16,
          screws=((9.0, 16.0),)).save("tab.png")
    plate(PLATE_STEEL, tab_outer, tone=lambda x, y: grain(x, y) - 0.04 * (y - 16) / 16, band=True,
          screws=((10.0, 16.0),), light=BLUE).save("tab_selected.png")


def button_outer(x, y):
    return max(sd_box(x, y, 64.0, 16.0, 63.5, 15.5, 1.0), (abs(x - 64.0) + abs(y - 16.0)) / math.sqrt(2) - 72.5)


def buttons():
    def rows(y):
        # Brushed along: a function of the row alone, so the middle stretches.
        return -0.09 * (y - 16) / 16 + 0.03 * math.sin(y * 2.3) + 0.015 * math.sin(y * 5.1 + 1.0)

    plate(PLATE_STEEL, button_outer, tone=lambda x, y: rows(y), dark_bevel=0.45).save("button_plain.png")
    plate(ANODIZED, button_outer, tone=lambda x, y: rows(y), band=True, band_material=STEEL).save("button.png")
    plate(WARNING, button_outer, tone=lambda x, y: rows(y), band=True, band_material=DARK_STEEL).save(
        "button_danger.png")


def spark():
    s = 32
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5 - 16, y + 0.5 - 16
            d = math.hypot(X, Y)
            star = math.exp(-(abs(X) * abs(Y)) / 3.0) * math.exp(-(d / 9.0) ** 2)
            a = 0.85 * star + 0.6 * math.exp(-(d / 2.6) ** 2) + 0.2 * math.exp(-(d / 6.0) ** 2)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(13.0, 15.5, d))
    return img.save("spark.png")


# --- The boot (opening) ---------------------------------------------------------------------------------------------

# The scan line, 64 x 64, light, stretched across the body: a bright line across its middle, a glow round it, and a
# long trail above it (where it has passed) fading upward.

def scan():
    s = 64
    img = white(s, s)
    for y in range(s):
        v = (y + 0.5) / s
        core = math.exp(-((v - 0.5) / 0.022) ** 2)
        halo = math.exp(-((v - 0.5) / 0.08) ** 2)
        trail = 0.4 * math.exp(-(0.5 - v) / 0.16) if v < 0.5 else 0.0
        a = clamp(core + 0.45 * halo + trail) * (1 - smoothstep(0.9, 1.0, v)) * smoothstep(0.0, 0.08, v)
        for x in range(s):
            img.a[y * s + x] = a
    return img.save("scan.png")


# The wireframe, 128 x 128, light, tiled both ways: a blueprint grid, major lines every 64 (at 32 + 64k, off the wrap)
# with a node where they cross, minor lines every 16, faint scanlines every 4 rows, over a faint sheet of light.

def holo():
    s = 128
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            mx, my = abs(wrap_d(X - 32, 64)), abs(wrap_d(Y - 32, 64))
            nx, ny = abs(wrap_d(X - 8, 16)), abs(wrap_d(Y - 8, 16))
            a = 0.75 * max(cover(mx - 0.5, 0.7), cover(my - 0.5, 0.7))
            a = max(a, 0.28 * max(cover(nx - 0.4, 0.7), cover(ny - 0.4, 0.7)))
            a = max(a, cover(max(mx, my) - 2.2, 0.7))
            a += 0.08 * (1.0 if int(Y) % 4 == 0 else 0.0) + 0.07
            img.a[y * s + x] = clamp(a)
    return img.save("holo.png")


# A HUD bracket, 64 x 64, light, drawn for the top left corner: an L along the top and left edges with ticks along it,
# a small square inside its corner.

def bracket():
    s = 64
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            d = min(sd_box(X, Y, 24, 4, 21, 2.2), sd_box(X, Y, 4, 24, 2.2, 21))
            ticks = min(sd_box(X, Y, 18 + 10 * k, 9.5, 0.7, 2.4) for k in range(3))
            ticks = min(ticks, min(sd_box(X, Y, 9.5, 18 + 10 * k, 2.4, 0.7) for k in range(3)))
            sq = sd_box(X, Y, 11, 11, 2.4, 2.4)
            a = cover(d, 0.8) + 0.7 * cover(ticks, 0.7) + 0.85 * cover(sq, 0.7)
            a += 0.25 * math.exp(-max(0.0, d) / 2.5) * (1 - cover(d, 0.8))
            img.a[y * s + x] = clamp(a)
    return img.save("bracket.png")


# The loading bar, 128 x 16, light: sixteen blocks in a row, the bar cut short as it fills (never stretched).

def bar():
    w, h = 128, 16
    img = white(w, h)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            u = (X % 8) - 4
            blk = sd_box(u, Y, 0, 8, 2.8, 5.0, 0.8)
            img.a[y * w + x] = clamp(cover(blk, 0.7) * (0.85 + 0.15 * (1 - Y / h)))
    return img.save("bar.png")


def bit():
    s = 16
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5 - 8, y + 0.5 - 8
            a = cover(sd_box(X, Y, 0, 0, 2.2, 2.2), 0.7) + 0.45 * math.exp(-(math.hypot(X, Y) / 3.5) ** 2)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(6.5, 7.8, max(abs(X), abs(Y))))
    return img.save("bit.png")


# --- The scrapping (closing) ----------------------------------------------------------------------------------------

# A plate's seam, 128 x 128, light (amber, added), stretched over each plate: a cut line just inside its edge, brighter
# in dashes like a cutting torch's, a soft glow inward.

def seam():
    s = 128
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            e = min(X, Y, s - X, s - Y)
            line = cover(abs(e - 2.0) - 0.6, 0.7)
            along = X if min(Y, s - Y) < min(X, s - X) else Y
            dash = 0.8 + 0.2 * math.sin(along * 0.45)
            img.a[y * s + x] = clamp(line * dash + 0.22 * math.exp(-max(0.0, e - 2.0) / 3.0) * (1 - line))
    return img.save("seam.png")


# A bolt, 32 x 32: a hex head of steel with a dark socket, lit from the top left.

def bolt():
    s = 32
    c = 16.0
    img = Image(s, s)
    hexpts = [(c + 11.5 * math.cos(math.radians(60 * k)), c + 11.5 * math.sin(math.radians(60 * k))) for k in range(6)]
    m = Metal()
    m.facets(hexpts, bevel=1.6, top=1.2, ridge=0.25)
    m.build(s, s)
    m.draw(img, STEEL, shade=0.55, offset=(0.9, 1.3), blur=0.8, spec=0.55, gloss=24)
    for y in range(s):
        for x in range(s):
            i = y * s + x
            if img.a[i] > 0.5:
                img.darken(i, 0.75 * cover(sd_poly(x + 0.5, y + 0.5, [(c + 4 * math.cos(math.radians(60 * k)),
                                                                       c + 4 * math.sin(math.radians(60 * k)))
                                                                      for k in range(6)]), 0.7))
    return img.save("bolt.png")


# An arm's strut, 128 x 32, drawn along it (shoulder to elbow, elbow to claw): a steel strut, a chrome piston rod
# showing through its middle, copper collars at its ends.

def strut():
    w, h = 128, 32
    img = Image(w, h)
    m = Metal()
    m.bar([(10, 16), (50, 16)], 11.5, 11.5, 0.0)
    m.bar([(78, 16), (118, 16)], 11.5, 11.5, 0.0)
    m.bar([(40, 16), (88, 16)], 6.5, 6.5, 0.4)
    m.build(w, h)
    m.draw(img, STEEL, shade=0.45, offset=(0.6, 1.2), blur=0.8, spec=0.6, gloss=26)
    c = Metal()
    for cx in (8.0, 120.0):
        c.shape(lambda x, y, cx=cx: sd_box(x, y, cx, 16, 6, 13, 3), (cx - 8, 1, cx + 8, 31), bevel=1.6, top=1.4, z=0.8)
    c.build(w, h)
    c.draw(img, COPPER, shade=0.45, offset=(0.6, 1.0), blur=0.7, spec=0.55, gloss=22)
    return img.save("strut.png")


# The claw, 256 x 64: four frames of 64, the claw pointing right: open, closed, a joint's hub (a copper ring round a
# steel bolt), and a blank.

def claw():
    w, h = 256, 64
    img = Image(w, h)
    m = Metal()
    for f, spread in ((0, 1.0), (1, 0.0)):
        ox = 64 * f
        m.shape(lambda x, y, ox=ox: sd_box(x, y, ox + 16, 32, 9, 12, 4), (ox + 4, 18, ox + 28, 46), bevel=2.0, top=1.6)
        for sgn in (-1, 1):
            tip = (ox + 56, 32 + sgn * (6 + 14 * spread))
            mid = (ox + 40, 32 + sgn * (10 + 10 * spread))
            m.bar([(ox + 22, 32 + sgn * 6), mid, tip], 3.6, 2.4, 0.6)
            m.bar([tip, (tip[0] + 3, tip[1] - sgn * 5)], 2.4, 1.6, 0.6)
    m.build(w, h)
    m.draw(img, STEEL, shade=0.55, offset=(0.8, 1.2), blur=0.8, spec=0.6, gloss=24)
    hub = Metal()
    hub.shape(lambda x, y: abs(math.hypot(x - 160, y - 32) - 20) - 6, (130, 2, 190, 62), bevel=1.8, top=1.4)
    hub.dome(160, 32, 8.0, 0.6)
    for f in (0, 1):
        hub.dome(64 * f + 16, 32, 4.0, 1.6)
    hub.build(w, h)
    hub.draw(img, COPPER, shade=0.5, offset=(0.8, 1.2), blur=0.8, spec=0.55, gloss=22)
    return img.save("claw.png")


# A rail, 32 x 128, repeating down the bag's side: a steel I-beam with rack teeth down its right (turned for the other
# side), bolted every 64.

def rail():
    w, h = 32, 128
    img = Image(w, h)
    m = Metal()
    m.shape(lambda x, y: sd_box(x, y, 13, 64, 9, 120), (0, -64, 26, 192), bevel=2.0, top=1.4)
    for k in range(-1, 18):
        c = 4 + 8 * k
        m.shape(lambda x, y, c=c: sd_box(x, y, 25, c, 4, 2.4, 0.8), (19, c - 4, 31, c + 4), bevel=1.0, top=1.2, z=0.2)
    for k in range(-1, 3):
        m.dome(13, 32 + 64 * k, 2.4, 1.4)
    m.tile(None, 128)
    m.build(w, h)
    m.draw(img, DARK_STEEL, shade=0.5, offset=(0.8, 1.2), blur=0.8, spec=0.5, gloss=22,
           tone=steel_grain(4601, False, 0.04))
    return img.save("rail.png")


# The bin, 128 x 64, tiled across the bag's bottom: a compactor's heavy steel front, a rolled lip along its top, ribs
# every 32 (at 16 + 32k), vents between them and an amber warning light on each second rib.

def bin_front():
    w, h = 128, 64
    img = Image(w, h)
    m = Metal()
    m.shape(lambda x, y: sd_box(x, y, 64, 38, 90, 26), (-30, 10, 158, 66), bevel=2.0, top=1.2)
    m.bar([(-30, 7), (158, 7)], 5.0, 5.0, 0.6)
    for k in range(-1, 5):
        c = 16 + 32 * k
        m.shape(lambda x, y, c=c: sd_box(x, y, c, 38, 3.2, 24, 1.2), (c - 5, 12, c + 5, 64), bevel=1.2, top=1.4, z=0.8)
        for dy in (20.0, 54.0):
            m.dome(c, dy, 1.6, 2.2)
    m.tile(128)
    m.build(w, h)
    m.draw(img, DARK_STEEL, shade=0.5, offset=(0.8, 1.4), blur=0.9, spec=0.45, gloss=20,
           tone=steel_grain(4701, True, 0.05))
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if img.a[i] <= 0.5:
                continue
            X, Y = x + 0.5, y + 0.5
            u = wrap_d(X, 32)
            for sy in (28.0, 36.0, 44.0):
                img.darken(i, 0.8 * cover(sd_box(u, Y, 0, sy, 9.0, 1.4, 1.2), 0.7))
            dl = math.hypot(wrap_d(X - 48, 64), Y - 15)
            img.lighten(i, AMBER, 0.95 * cover(dl - 2.0, 0.8) + 0.4 * math.exp(-(dl / 4.0) ** 2))
    return img.save("bin.png")


# A ram's head, 32 x 64, drawn for the left ram (its face on the right): a steel block, ridged where it presses, two
# bolts.

def jaw():
    w, h = 32, 64
    img = Image(w, h)
    m = Metal()
    m.shape(lambda x, y: sd_box(x, y, 14, 32, 10, 28, 2.5), (2, 2, 26, 62), bevel=2.2, top=1.5)
    for k in range(6):
        c = 9 + 9.2 * k
        m.shape(lambda x, y, c=c: sd_box(x, y, 25.0, c, 3.0, 2.6, 1.0), (20, c - 4, 29, c + 4), bevel=1.0, top=1.2,
                z=0.3)
    for dy in (14.0, 50.0):
        m.dome(12, dy, 2.6, 1.6)
    m.build(w, h)
    m.draw(img, STEEL, shade=0.5, offset=(0.8, 1.3), blur=0.8, spec=0.55, gloss=22)
    return img.save("jaw.png")


# The cube, 64 x 64: what is left, scrap crushed into a block: crumpled pieces of steel, copper and the body's dark
# plate, their creases dark, a stray blue wire, bevelled and lit from the top left.

def cube():
    s = 64
    img = Image(s, s)
    cells = Cells(4801, 64, 6, 0.9)
    rng = random.Random(4802)
    kinds = [rng.choice((STEEL, STEEL, DARK_STEEL, COPPER, PLATE_STEEL)) for _ in range(36)]
    tilts = [(rng.uniform(-1, 1), rng.uniform(-1, 1)) for _ in range(36)]
    wire = Lines(margin=3)
    wire.add(bezier((6, 40), (24, 22), (36, 58), (58, 30), 30))
    wire.build(s, s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            outer = sd_box(X, Y, 32, 32, 28, 28, 3)
            if outer > 1.0:
                continue
            e, cid, _ = cells.near(X, Y)
            tx, ty = tilts[cid]
            diff = 0.5 + 0.35 * (-(tx * LIGHT[0] + ty * LIGHT[1]))
            bevel = smoothstep(0, 3.5, -outer)
            t = 0.25 + 0.5 * diff * (0.7 + 0.3 * bevel) + 0.2 * (1 - bevel) * (-(X + Y - 64) / 64)
            col = ramp(kinds[cid], t)
            col = mix(col, SHADE, 0.75 * cover(e - 0.6, 0.8))
            dw = wire.dist(X, Y)
            col = mix(col, mix(BLUE, (0.85, 0.95, 1.0), cover(dw - 0.4, 0.6)), cover(dw - 1.3, 0.7))
            img.over(y * s + x, col, cover(outer, 0.8))
    return img.save("cube.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "conduit.png": (32, 256), "crown.png": (128, 32), "trim.png": (64, 16),
         "crest.png": (128, 128), "glow.png": (128, 128), "scanner.png": (128, 128), "cell.png": (64, 128),
         "corner_tl.png": (64, 64), "corner_tr.png": (64, 64), "corner_bl.png": (64, 64), "corner_br.png": (64, 64),
         "tab.png": (128, 32), "tab_selected.png": (128, 32), "button_plain.png": (128, 32), "button.png": (128, 32),
         "button_danger.png": (128, 32), "spark.png": (32, 32), "scan.png": (64, 64), "holo.png": (128, 128),
         "bracket.png": (64, 64), "bar.png": (128, 16), "bit.png": (16, 16), "seam.png": (128, 128),
         "bolt.png": (32, 32), "strut.png": (128, 32), "claw.png": (256, 64), "rail.png": (32, 128),
         "bin.png": (128, 64), "jaw.png": (32, 64), "cube.png": (64, 64)}


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("conduit.png", (False,)), ("crown.png", (True,)),
                       ("trim.png", (True,)), ("holo.png", (True, False)), ("rail.png", (False,)),
                       ("bin.png", (True,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "glow.png", "scanner.png", "cell.png", "spark.png", "bit.png", "bolt.png", "claw.png",
                 "jaw.png", "cube.png"):
        ok &= check_edges(name)
    ok &= check_edges("crown.png", ("left", "right", "top"))
    ok &= check_edges("trim.png", ("left", "right", "bottom"))
    ok &= check_edges("conduit.png", ("top", "bottom"))
    ok &= check_edges("rail.png", ("top", "bottom", "right"))
    ok &= check_edges("bin.png", ("left", "right", "bottom"))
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
    for name in ("crest.png", "cell.png", "scanner.png", "claw.png", "cube.png", "strut.png", "bin.png"):
        col, lum, cov = stats(name)
        print("  cover %-17s %.3f, mean (%.2f, %.2f, %.2f)" % (name, cov, col[0], col[1], col[2]))
    return ok


PREVIEWS = ["crest.png", "cell.png", "corner_tl.png", "bolt.png", "jaw.png", "cube.png", "scanner.png", "bracket.png"]

MAKERS = [body, conduit, crown, trim, crest, glow, scanner, cell, corners, tabs, buttons, spark, scan, holo, bracket,
          bar, bit, seam, bolt, strut, claw, rail, bin_front, jaw, cube]


def main():
    os.makedirs(OUT, exist_ok=True)
    only = set(sys.argv[1:])
    if "preview" in only:
        for name in PREVIEWS:
            w, h, _ = read_rgba(name)
            preview(name, 2 if w >= 64 else 1, max(1, h // 32))
        preview("claw.png", 4, 2)
        preview("strut.png", 2, 2)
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
