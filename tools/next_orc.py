#!/usr/bin/env python3
# Makes the Races - Orc theme's art (a BetterBags Next theme): Orgrimmar, where "spiked metal towers line the city's
# streets", rebuilt in "new iron and stone buildings" behind "stout walls, massive gates, and tall towers"; the war drums
# orcs carry into battle; a people "wielding axes and hammers", "prizing blood and honor above all things"; and the
# red-and-black of the Horde's banners (warcraft.wiki.gg). Hide and timber are the brief's. Everything drawn here is this
# theme's own design in that spirit: no Horde crest, no game art copied, and no hanging cloth or banners (their red and
# black go into the tabs). A dark tanned hide for the body (a soft leather grain, faint lighter mottling, two faint
# stitched seams); a charred timber post bound in black iron, a short iron spike jutting from each band toward the
# feather, each side its own drawing; a black iron band with rivets and a row of upward spikes on a timber beam along the
# top and a lashed log along the bottom; the emblem, a war drum's laced hide head with a red three-claw mark in an iron
# rim, two crossed axes behind it; a war drum on its side with its mallet; a crossed pair of axes on an iron boss; an iron
# brazier and its fire; solid black-iron corner caps with a rivet boss and a spike out of the corner; blood-red and black
# tabs with a swallow-tail end and iron-rimmed buttons. The engine's art: a timber beam bound in iron, one iron spike, a
# shock ring, a puff of dust, a giant war axe as it strikes, its trail, the gash it leaves, a spark and a timber chip.
# Light (glow, ember, mote, glint, spark, trail, edge, line, shock, dust, gash) is white, its shape in the alpha, so the
# theme tints it; everything else is in its own colours. Lit from the top left: iron, timber and hide are height
# fields, coverage supersampled 4 x 4 at the edges, and shaded. Every random source is seeded: runs are byte-identical.
# Standard library only; the shared drawing helpers (PNG, height fields, fire, checks) are tools/next_bloodelf.py's,
# copied (Metal's forged shapes take a bump: a height added inside, for grain). Run from the addon's root:
#   python3 tools/next_orc.py              (everything, then the checks)
#   python3 tools/next_orc.py body crest   (only those)
#   python3 tools/next_orc.py preview      (ASCII previews of the shapes, from the files written)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Orc")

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
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55: dark tanned hide, charred timber, black iron with a
# warm sheen, a bright ground steel edge, blood red (war paint, the banners), pale hide for a drum head, rope and sinew,
# freshly split wood, black cloth, leather, and fire (deep red at its coolest, through orange and gold to a white-gold
# core).

BODY_MEAN = (0.17, 0.11, 0.08)
HIDE = [(0.0, (0.035, 0.02, 0.012)), (0.3, (0.1, 0.062, 0.04)), (0.55, (0.17, 0.11, 0.075)), (0.8, (0.3, 0.2, 0.13)),
        (1.0, (0.5, 0.36, 0.24))]
TIMBER = [(0.0, (0.03, 0.018, 0.01)), (0.3, (0.1, 0.06, 0.033)), (0.55, (0.22, 0.135, 0.072)),
          (0.8, (0.36, 0.24, 0.13)), (1.0, (0.56, 0.42, 0.26))]
IRON = [(0.0, (0.015, 0.014, 0.013)), (0.3, (0.06, 0.055, 0.052)), (0.55, (0.15, 0.135, 0.125)),
        (0.8, (0.32, 0.285, 0.25)), (1.0, (0.66, 0.57, 0.46))]
STEEL = [(0.0, (0.06, 0.06, 0.06)), (0.3, (0.24, 0.23, 0.22)), (0.55, (0.5, 0.48, 0.45)), (0.8, (0.74, 0.71, 0.66)),
         (1.0, (0.95, 0.92, 0.86))]
BLOOD = [(0.0, (0.04, 0.004, 0.004)), (0.3, (0.16, 0.015, 0.012)), (0.55, (0.36, 0.04, 0.03)),
         (0.8, (0.56, 0.08, 0.05)), (1.0, (0.85, 0.3, 0.18))]
BLACK = [(0.0, (0.01, 0.008, 0.008)), (0.3, (0.03, 0.025, 0.024)), (0.55, (0.065, 0.055, 0.05)),
         (0.8, (0.13, 0.11, 0.1)), (1.0, (0.3, 0.26, 0.22))]
VELLUM = [(0.0, (0.16, 0.1, 0.05)), (0.3, (0.4, 0.29, 0.17)), (0.55, (0.64, 0.5, 0.33)), (0.8, (0.78, 0.66, 0.46)),
          (1.0, (0.93, 0.85, 0.68))]
ROPE = [(0.0, (0.1, 0.07, 0.035)), (0.3, (0.3, 0.22, 0.12)), (0.55, (0.52, 0.4, 0.24)), (0.8, (0.68, 0.55, 0.36)),
        (1.0, (0.86, 0.75, 0.56))]
LEATHER = [(0.0, (0.03, 0.015, 0.01)), (0.3, (0.1, 0.05, 0.03)), (0.55, (0.24, 0.12, 0.07)), (0.8, (0.4, 0.22, 0.13)),
           (1.0, (0.62, 0.4, 0.26))]
FRESH = [(0.0, (0.14, 0.08, 0.035)), (0.3, (0.38, 0.25, 0.13)), (0.55, (0.62, 0.45, 0.26)), (0.8, (0.78, 0.62, 0.4)),
         (1.0, (0.94, 0.84, 0.64))]
BRASS = IRON
SHADE = (0.02, 0.012, 0.008)
FIRE = [(0.0, (0.42, 0.03, 0.02)), (0.22, (0.78, 0.1, 0.03)), (0.45, (0.98, 0.33, 0.05)), (0.65, (1.0, 0.6, 0.14)),
        (0.82, (1.0, 0.82, 0.38)), (1.0, (1.0, 0.98, 0.86))]
RED_PAINT = (0.62, 0.06, 0.04)
EMBER_C = (1.0, 0.45, 0.12)


def timber_tone(seed, period, along_x, scale=1.0):
    """Charred timber on its ramp: a grain running along it (fine streaks), a few dark checks (cracks along the grain),
    blackened patches. period: the length it repeats over (a multiple of 32), along x or y."""
    n = Noise(seed, 32, max(1, period // 32))
    k = Noise(seed + 1, 32, max(1, period // 64))
    c = Noise(seed + 2, 16, max(1, period // 64))

    def tone(x, y):
        a, b = (y, x) if along_x else (x, y)
        g = n.fbm(a / 2.0, b / 32.0, 3)
        r = 1 - abs(k.fbm(a / 2.0 + 50, b / 64.0, 2))
        crack = smoothstep(0.95, 0.995, r)
        char = c.fbm(a / 4.0 + 20, b / 64.0, 2)
        return scale * (0.12 * g - 0.3 * crack - 0.09 * max(0.0, char))

    def bump(x, y):
        a, b = (y, x) if along_x else (x, y)
        return 0.35 * n.fbm(a / 2.0, b / 32.0, 3) - 0.7 * smoothstep(0.95, 0.995, 1 - abs(k.fbm(a / 2.0 + 50, b / 64.0, 2)))

    return tone, bump


def iron_tone(seed, size=16, amp=1.0):
    """Hammered iron: soft dents on its ramp."""
    n = Noise(seed, 32, 32)

    def tone(x, y):
        return amp * 0.06 * n.fbm(x / size * 4, y / size * 4, 2)

    return tone


# --- Body -----------------------------------------------------------------------------------------------------------
# The body, 256 x 256, opaque, tiled both ways: dark tanned hide. A height field of soft wrinkles (ridged noise) and a
# fine pebbled grain, shaded from the top left; a faint lighter mottling; two stitched seams (one across, one down, each
# a loop of the tile) pressed in as grooves, each crossed every 8 by a faint sinew stitch. Rescaled to BODY_MEAN.

def seam_h(x):
    return 100 + 7 * math.sin(TAU * x / 256) + 3 * math.sin(TAU * 3 * x / 256 + 1.0)


def seam_v(y):
    return 176 + 6 * math.sin(TAU * 2 * y / 256 + 0.5)


def body():
    s = 256
    wr, pore, broad, mot = Noise(10101, 8, 8), Noise(10102, 128, 128), Noise(10103, 4, 4), Noise(10104, 16, 16)
    H = [0.0] * (s * s)
    seam = [None] * (s * s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            r = 1 - abs(wr.fbm(X / 32, Y / 32, 3))
            hh = -0.8 * r ** 8 + 0.45 * pore.at(X / 2, Y / 2) + 0.4 * wr.fbm(X / 32 + 3, Y / 32 + 5, 2)
            # The seams: distance across each, and where along it (for the stitches).
            dh = wrap_d(Y - seam_h(X), s) / math.sqrt(1 + (TAU * 7 / 256 * math.cos(TAU * X / 256)) ** 2)
            dv = wrap_d(X - seam_v(Y), s)
            best = (abs(dh), dh, X) if abs(dh) < abs(dv) else (abs(dv), dv, Y)
            seam[y * s + x] = best
            hh -= 1.6 * math.exp(-(best[0] / 1.1) ** 2)
            hh += 0.5 * math.exp(-((best[0] - 2.6) / 1.2) ** 2)
            H[y * s + x] = hh
    base = []
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            gx = (H[y * s + (x + 1) % s] - H[y * s + (x - 1) % s]) * 0.5
            gy = (H[((y + 1) % s) * s + x] - H[((y - 1) % s) * s + x]) * 0.5
            n = norm3(-gx * 0.9, -gy * 0.9, 1.0)
            t = 0.55 + (dot_l(n) - LIGHT[2]) * 0.9 + 0.09 * broad.fbm(X / 64, Y / 64, 2)
            t += 0.07 * smoothstep(0.15, 0.6, mot.fbm(X / 16, Y / 16, 3))
            col = ramp(HIDE, t)
            sp = 0.05 * dot_h(n) ** 12
            col = (col[0] + sp, col[1] + sp * 0.9, col[2] + sp * 0.75)
            ad, sd, along = seam[y * s + x]
            ph = wrap_d(along, 8)
            st = cover(abs(ph) - 0.7, 0.6) * cover(ad - 3.2, 0.8)
            if st > 0:
                col = mix(col, (0.36, 0.27, 0.19), 0.5 * st)
            base.append(col)
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    n = s * s
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / n)
        chans[c][:] = [b[c] * k for b in base]
    return img.save("body.png")


# --- Frame ----------------------------------------------------------------------------------------------------------
# The frame, 32 x 256, tiled down (down the bag's inner side, the feather on its left): a charred timber post (x 10.5
# to 26.5) bound by a black iron band every 128 (y 64 and 192, x 9 to 28, two rivets on each) with a short iron spike
# jutting from the band toward the feather (its tip at x 2.5), a nail head halfway between. frame_outer.png: the same for the outer side (its spikes
# pointing right, out of the bag), its height fields mirrored and shaded afresh, so it is still lit from the top left.

def frame_art(right):
    w, h = 32, 256
    img = Image(w, h)
    mapping = (lambda x, y: (w - x, y)) if right else None
    tone, bump = timber_tone(10201, 256, False)
    post = Forge()
    post.shape(lambda x, y: sd_box(x, y, 18.5, 128, 8.0, 200, 0.0), (10.0, -80, 27, 336), bevel=2.2, top=1.3,
               bump=bump)
    post.build(w, h)
    post.draw(img, TIMBER, shade=0.55, offset=(1.0, 1.4), blur=1.0, spec=0.12, gloss=14, gain=1.1, mapping=mapping,
              tone=(lambda x, y: tone(w - x, y)) if right else tone)
    m = Forge()
    for k in range(-1, 3):
        cy = 64 + 128 * k
        m.spike((2.5, cy), (11.0, cy), 4.2, z=0.3)
        m.shape(lambda x, y, cy=cy: sd_box(x, y, 18.5, cy, 9.5, 6.0, 1.0), (8, cy - 7, 29, cy + 7), bevel=1.2,
                top=1.2, z=0.6)
        for rx in (14.0, 23.0):
            m.dome(rx, cy, 1.9, 1.4)
        m.dome(18.5, cy + 64, 1.4, 0.9)
    m.build(w, h)
    m.draw(img, IRON, shade=0.55, offset=(0.9, 1.3), blur=0.8, spec=0.5, gloss=22, mapping=mapping,
           tone=iron_tone(10202))
    return img


def frame():
    frame_art(False).save("frame.png")
    return frame_art(True).save("frame_outer.png")


# --- Top and base ---------------------------------------------------------------------------------------------------
# The top, 256 x 64, tiled across (along the bag's top): a row of upward iron spikes every 32 (tips at y 3, their roots
# behind the band), a black iron band (y 22 to 36) with a rivet between each pair of spikes, on a charred timber beam
# (y 35 to 58) with its grain along it. Clear above the spikes and below the beam.

def top():
    w, h = 256, 64
    img = Image(w, h)
    tone, bump = timber_tone(10301, 256, True)
    beam = Forge()
    beam.shape(lambda x, y: sd_box(x, y, 128, 46.5, 200, 11.5, 0.0), (-80, 35, 336, 58), bevel=2.2, top=1.3,
               bump=bump)
    beam.build(w, h)
    beam.draw(img, TIMBER, shade=0.55, offset=(1.0, 1.5), blur=1.0, spec=0.12, gloss=14, gain=1.1, tone=tone)
    sp = Forge()
    for k in range(8):
        cx = 32.0 * k + 8
        sp.spike((cx, 3.0), (cx, 26.0), 5.5)
    sp.tile(256)
    sp.build(w, h)
    sp.draw(img, IRON, shade=0.5, offset=(1.0, 1.4), blur=0.9, spec=0.6, gloss=24, tone=iron_tone(10302))
    band = Forge()
    band.shape(lambda x, y: sd_box(x, y, 128, 29.0, 200, 7.0, 0.0), (-80, 22, 336, 36), bevel=1.4, top=1.2,
               z=0.5)
    for k in range(8):
        band.dome(32.0 * k + 24, 29.0, 2.6, 1.3)
    band.tile(256)
    band.build(w, h)
    band.draw(img, IRON, shade=0.55, offset=(0.9, 1.4), blur=0.9, spec=0.55, gloss=22, tone=iron_tone(10303))
    return img.save("top.png")


# The base, 128 x 16, tiled across (along the bag's bottom): a round charred log (y 2.3 to 12.9), its grain along it,
# lashed with four turns of rope every 64.

def base():
    w, h = 128, 16
    img = Image(w, h)
    tone, _ = timber_tone(10401, 128, True, scale=0.8)
    log = Forge()
    log.bar([(-30, 7.6), (158, 7.6)], 5.3, 5.3, 0.0)
    log.build(w, h)
    log.draw(img, TIMBER, shade=0.5, offset=(0.6, 1.0), blur=0.7, spec=0.12, gloss=14, gain=1.0, tone=tone)
    rope = Forge()
    for x0 in (32.0, 96.0):
        for k in range(4):
            xx = x0 - 4.2 + 2.8 * k
            rope.bar([(xx - 1.6, 3.0), (xx + 1.6, 12.2)], 1.15, 1.15, 0.0)
    rope.build(w, h)
    rope.draw(img, ROPE, shade=0.55, offset=(0.6, 0.6), blur=0.5, spec=0.15, gloss=14, gain=1.0,
              tone=lambda x, y: 0.09 * math.sin((x * 1.7 - y * 0.5) * 2.2))
    return img.save("base.png")


# --- Corners --------------------------------------------------------------------------------------------------------
# A small bag's corners, 64 x 64: a solid black iron cap 44 across (10 to 54) that caps the joint where the top, the posts
# and the base end (they run under it): bevelled edges, a raised rim inset along them with a rivet at each of its
# corners, a blood-red painted ring, and in its middle a big rivet boss on a collar; one iron spike points diagonally out
# of the bag's corner (its tip 3.4 in from the file's corner). Each corner its own drawing, lit from the top left.

CORNER_LO, CORNER_HI = 10.0, 54.0


def corners():
    s, c, hw = 64, 32.0, (CORNER_HI - CORNER_LO) / 2
    r = hw - 4.0
    for name, sx, sy in (("corner_tl.png", -1, -1), ("corner_tr.png", 1, -1), ("corner_bl.png", -1, 1),
                         ("corner_br.png", 1, 1)):
        img = Image(s, s)
        sp = Forge()
        sp.spike((c + sx * 28.6, c + sy * 28.6), (c + sx * 15.0, c + sy * 15.0), 7.0, ridge=0.7)
        sp.build(s, s)
        sp.draw(img, IRON, shade=0.5, offset=(1.0, 1.4), blur=0.9, spec=0.6, gloss=24)
        cap = Forge()
        cap.shape(lambda x, y: sd_box(x, y, c, c, hw, hw, 2.0), (CORNER_LO, CORNER_LO, CORNER_HI, CORNER_HI),
                  bevel=2.6, top=1.5, ridge=0.02)
        cap.build(s, s)
        cap.draw(img, IRON, shade=0.6, offset=(1.2, 1.7), blur=1.0, spec=0.45, gloss=20, gain=1.15,
                 tone=iron_tone(10501 + sx + 3 * sy, 12, 1.4))
        # The painted ring, under the rim and boss.
        rough = Noise(10511 + sx + 3 * sy, 16, 16)
        ring = circle_pts(c, c, 12.6, 120)
        paint(img, ring, lambda t: 1.5, RED_PAINT, 0.8, rough=lambda x, y: 0.7 * rough.fbm(x / 3, y / 3, 2))
        g = Forge()
        g.shape(lambda x, y: abs(sd_box(x, y, c, c, r, r, 1.2)) - 0.9, (c - r - 2, c - r - 2, c + r + 2, c + r + 2),
                bevel=0.7, top=0.8, z=0.4, ridge=0.1)
        for ax in (-1, 1):
            for ay in (-1, 1):
                g.dome(c + ax * r, c + ay * r, 2.0, 0.6)
        g.shape(lambda x, y: max(math.hypot(x - c, y - c) - 9.6, 6.4 - math.hypot(x - c, y - c)),
                (c - 10, c - 10, c + 10, c + 10), bevel=0.9, top=0.9, z=0.6, ridge=0.12)
        g.dome(c, c, 6.6, 0.8)
        g.build(s, s)
        g.draw(img, IRON, shade=0.55, offset=(0.9, 1.3), blur=0.8, spec=0.65, gloss=24)
        img.save(name)


# --- Axes -----------------------------------------------------------------------------------------------------------
# An axe head in its own frame: v along the haft (toward the butt), u across it, the blade out to +u: a socket round the
# haft's end, a bearded blade flaring to a curved edge, a short back spike. head() places one, scale times its size.

def head_pts():
    top_ = bezier((4.0, -7.0), (13.0, -9.0), (22.0, -15.0), (30.0, -23.0), 10)
    edge = bezier((30.0, -23.0), (41.0, -10.0), (42.0, 12.0), (30.0, 26.0), 16)
    beard = bezier((30.0, 26.0), (22.0, 17.0), (13.0, 10.0), (4.0, 8.0), 10)
    return top_ + edge[1:] + beard[1:], edge


HEAD_PTS, HEAD_EDGE = head_pts()


def axe_parts(cx, cy, vx, vy, sgn, scale):
    """World points of an axe head at (cx, cy), the haft running (vx, vy) toward its butt, the blade on the sgn side."""
    ux, uy = -vy * sgn, vx * sgn

    def P(p):
        u, v = p
        return (cx + scale * (u * ux + v * vx), cy + scale * (u * uy + v * vy))

    blade = [P(p) for p in HEAD_PTS]
    edge = [P(p) for p in HEAD_EDGE]
    socket = [P(p) for p in ((-5.5, -10.0), (5.5, -10.0), (5.5, 10.0), (-5.5, 10.0))]
    spike = [P(p) for p in ((-5.0, -4.0), (-15.0, 0.0), (-5.0, 4.0))]
    return blade, edge, socket, spike


def small_axe(img, butt, headc, sgn, scale, seed):
    hx, hy = headc
    dx, dy = butt[0] - hx, butt[1] - hy
    ln = math.hypot(dx, dy)
    vx, vy = dx / ln, dy / ln
    tone, bump = timber_tone(seed, 256, False, 0.8)
    hft = Forge()
    hft.bar([(hx - vx * 6 * scale, hy - vy * 6 * scale), butt], 3.0 * scale, 3.3 * scale, 0.0)
    hft.build(img.w, img.h)
    hft.draw(img, TIMBER, shade=0.5, offset=(1.0, 1.4), blur=0.9, spec=0.12, gloss=14,
             tone=lambda x, y: tone(x * 0.7 + y * 0.7, x * 0.7 - y * 0.7))
    # A leather grip near the butt.
    grip = Forge()
    for k in range(5):
        t = 0.62 + 0.06 * k
        px, py = hx + dx * t, hy + dy * t
        ux, uy = -vy, vx
        grip.bar([(px + ux * 3.6 * scale - vx * 1.2 * scale, py + uy * 3.6 * scale - vy * 1.2 * scale),
                  (px - ux * 3.6 * scale + vx * 1.2 * scale, py - uy * 3.6 * scale + vy * 1.2 * scale)],
                 1.25 * scale, 1.25 * scale, 0.0)
    grip.build(img.w, img.h)
    grip.draw(img, LEATHER, shade=0.4, offset=(0.6, 0.9), blur=0.6, spec=0.2, gloss=16)
    blade, edge, socket, spike = axe_parts(hx, hy, vx, vy, sgn, scale)
    f = Forge()
    sdf, bx = poly(blade)
    f.shape(sdf, bx, bevel=2.2 * scale, top=1.4, ridge=0.05)
    sdf2, bx2 = poly(socket)
    f.shape(sdf2, bx2, bevel=1.2, top=1.6, z=0.5)
    sp, bx3 = convex_sdf(spike)
    f.shape(sp, bx3, bevel=0.8, top=0.6, z=0.3, ridge=0.5)
    f.build(img.w, img.h)
    f.draw(img, IRON, shade=0.6, offset=(1.2, 1.7), blur=1.1, spec=0.55, gloss=22, tone=iron_tone(seed + 1, 10))
    st = Forge()
    st.shape(lambda x, y: max(sdf(x, y), polyline_dt(edge, x, y)[0] - 4.2 * scale), bx, bevel=1.4, top=1.0, z=1.4)
    st.build(img.w, img.h)
    st.draw(img, STEEL, shade=0, spec=0.7, gloss=26)
    r = Forge()
    r.dome(hx, hy, 2.0 * scale, 1.5)
    r.build(img.w, img.h)
    r.draw(img, IRON, shade=0.5, offset=(0.6, 0.9), blur=0.6, spec=0.7, gloss=24)


# --- Emblem ---------------------------------------------------------------------------------------------------------
# The crest, 128 x 128: two crossed axes behind (their heads at the top corners, blades facing out, their butts at the
# bottom corners), and over them a war drum's head seen face on: pale stretched hide laced to a black iron rim (twelve
# rivets) by a zigzag of cord, a blood-red three-claw mark slashed across it. Lit from the top left. The drum is
# 80 across in the middle; with the axes the art spans x 6 to 121, y 24 to 114.

def crest():
    s, c = 128, 64.0
    img = Image(s, s)
    small_axe(img, (110.0, 112.0), (34.0, 32.0), 1, 0.74, 10601)
    small_axe(img, (18.0, 112.0), (94.0, 32.0), -1, 0.74, 10611)
    rim = Forge()
    rim.shape(lambda x, y: max(math.hypot(x - c, y - c) - 40.0, 33.0 - math.hypot(x - c, y - c)), (22, 22, 106, 106),
              bevel=2.0, top=1.5, ridge=0.08)
    for k in range(12):
        a = math.radians(15 + 30 * k)
        rim.dome(c + 36.6 * math.cos(a), c + 36.6 * math.sin(a), 1.7, 1.3)
    rim.build(s, s)
    rim.draw(img, IRON, shade=0.65, offset=(1.4, 2.0), blur=1.4, spec=0.55, gloss=22, tone=iron_tone(10621))
    mot = Noise(10622, 16, 16)
    hd = Forge()
    hd.shape(lambda x, y: math.hypot(x - c, y - c) - 33.3, (30, 30, 98, 98), bevel=4.5, top=1.6,
             bump=lambda x, y: 0.5 * mot.fbm(x / 6, y / 6, 2))
    hd.build(s, s)
    hd.draw(img, VELLUM, shade=0, spec=0.12, gloss=12, gain=1.0,
            tone=lambda x, y: 0.06 * mot.fbm(x / 8 + 4, y / 8, 3) - 0.0025 * ((x - c) + (y - c)))
    # The rim's lip shades the hide at its top left.
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - c, y + 0.5 - c)
            if d < 33.5:
                lip = math.hypot(x + 0.5 - c + 1.6, y + 0.5 - c + 2.0)
                img.darken(y * s + x, 0.5 * smoothstep(30.0, 33.5, lip))
    # The three-claw mark: three curved slashes from the top right down to the bottom left, tapered at both ends.
    rough = Noise(10623, 32, 32)
    for k in (-1, 0, 1):
        off = 9.0 * k
        pts = bezier((c + 15 + off * 0.75, c - 19 + off * 0.65), (c + 5 + off * 0.75, c - 7 + off * 0.65),
                     (c - 3 + off * 0.75, c + 5 + off * 0.65), (c - 15 + off * 0.75, c + 18 + off * 0.65), 20)
        paint(img, pts, lambda t: 3.2 * math.sin(math.pi * clamp(t)) ** 0.7, RED_PAINT, 0.92,
              rough=lambda x, y: 0.8 * rough.fbm(x / 2.5, y / 2.5, 2))
    lace = Forge()
    pts = []
    for k in range(25):
        a = math.radians(15 * k)
        rr = 30.5 if k % 2 == 0 else 36.0
        pts.append((c + rr * math.cos(a), c + rr * math.sin(a)))
    for i in range(1, len(pts)):
        lace.bar([pts[i - 1], pts[i]], 0.95, 0.95, 0.4)
    for k in range(0, 24, 2):
        a = math.radians(15 * k)
        lace.dome(c + 30.5 * math.cos(a), c + 30.5 * math.sin(a), 1.3, 0.3)
    lace.build(s, s)
    lace.draw(img, ROPE, shade=0.5, offset=(0.6, 0.9), blur=0.6, spec=0.15, gloss=14)
    return img.save("crest.png")


def glow():
    s = 128
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 64, y + 0.5 - 64)
            img.a[y * s + x] = math.exp(-(d / 26.0) ** 2) * (1 - smoothstep(52.0, 62.0, d))
    return img.save("glow.png")


# --- Drum -----------------------------------------------------------------------------------------------------------
# The war drum, 128 x 128, on its side on two crossed-timber stands: a barrel of dark timber staves (x 18 to 110, a
# cylinder 54 tall), its near head (an ellipse on the left) of pale hide in an iron hoop with the red claw mark, laced
# to the far hoop by a zigzag of cord, two iron hoops round it; a mallet (a timber stick, a leather-bound head) poised
# above it, up and to the right.

def drum():
    s = 128
    img = Image(s, s)
    cy, R, x0, x1, rx = 70.0, 27.0, 28.0, 100.0, 10.0
    tone, bump = timber_tone(10701, 256, True, 0.9)
    stand = Forge()
    for xc in (44.0, 86.0):
        stand.bar([(xc - 13, 116.0), (xc + 9, 84.0)], 2.6, 2.6, 0.0)
        stand.bar([(xc + 13, 116.0), (xc - 9, 84.0)], 2.6, 2.6, 0.5)
    stand.build(s, s)
    stand.draw(img, TIMBER, shade=0.55, offset=(1.2, 1.6), blur=1.0, spec=0.1, gloss=14,
               tone=lambda x, y: tone(x * 0.7 + y * 0.7, x - y))

    def barrel_sdf(x, y):
        return min(sd_box(x, y, (x0 + x1) / 2, cy, (x1 - x0) / 2, R, 0.0), sd_ellipse(x, y, x1, cy, rx, R))

    def barrel_h(x, y):
        dy = clamp(abs(y - cy) / R, 0, 0.999)
        return 12.0 * math.sqrt(1 - dy * dy)

    staves = [cy - R * math.cos(math.radians(a)) for a in range(18, 180, 18)]

    def stave_tone(x, y):
        d = min(abs(y - sy) for sy in staves)
        return tone(x, y) - 0.3 * math.exp(-(d / 0.7) ** 2)

    bar = Forge()
    bar.shape(barrel_sdf, (x0 - 2, cy - R, x1 + rx, cy + R), bevel=1.0, top=0.3, bump=barrel_h)
    bar.build(s, s)
    bar.draw(img, TIMBER, shade=0.6, offset=(1.4, 2.0), blur=1.2, spec=0.12, gloss=14, depth=0.6, tone=stave_tone)
    # Hoops: the visible halves of rings round the barrel, bulging away from the near head.
    hp = Forge()
    for hx in (52.0, 82.0):
        pts = [(hx + rx * math.sqrt(max(0.0, 1 - ((yy - cy) / R) ** 2)), yy)
               for yy in [cy - R + 0.5 + k * (2 * R - 1) / 30 for k in range(31)]]
        hp.bar(pts, 2.2, 2.2, 0.0)
    hp.build(s, s)
    hp.draw(img, IRON, shade=0.5, offset=(0.8, 1.2), blur=0.7, spec=0.55, gloss=22)
    # The cord: from the near hoop to the far one and back.
    cord = Forge()
    ang = [12 + 22 * k for k in range(8)]
    pts = []
    for k, a in enumerate(ang):
        yy = cy - R * math.cos(math.radians(a))
        xa = x0 + 2 + rx * math.sqrt(max(0.0, 1 - ((yy - cy) / R) ** 2)) if k % 2 == 0 else \
            x1 - 3 + rx * math.sqrt(max(0.0, 1 - ((yy - cy) / R) ** 2))
        pts.append((xa, yy))
    for i in range(1, len(pts)):
        cord.bar([pts[i - 1], pts[i]], 0.9, 0.9, 0.0)
    cord.build(s, s)
    cord.draw(img, ROPE, shade=0.5, offset=(0.6, 0.9), blur=0.6, spec=0.15, gloss=14)
    # The near head.
    mot = Noise(10702, 16, 16)
    hd = Forge()
    hd.shape(lambda x, y: sd_ellipse(x, y, x0, cy, rx - 2.0, R - 2.0), (x0 - rx, cy - R, x0 + rx, cy + R), bevel=3.0,
             top=1.0, bump=lambda x, y: 0.4 * mot.fbm(x / 5, y / 5, 2))
    hd.build(s, s)
    hd.draw(img, VELLUM, shade=0, spec=0.1, gloss=12, gain=1.0, tone=lambda x, y: 0.05 - 0.004 * (y - cy))
    rough = Noise(10703, 32, 32)
    for k in (-1, 0, 1):
        pts = bezier((x0 + 3.5 + 2.2 * k, cy - 15 + 6 * k), (x0 + 1.5 + 2.2 * k, cy - 5 + 6 * k),
                     (x0 - 0.5 + 2.2 * k, cy + 4 + 6 * k), (x0 - 3.0 + 2.2 * k, cy + 12 + 6 * k), 12)
        paint(img, pts, lambda t: 1.3 * math.sin(math.pi * clamp(t)) ** 0.7, RED_PAINT, 0.92,
              rough=lambda x, y: 0.35 * rough.fbm(x / 2, y / 2, 2))
    hoop = Forge()
    hoop.bar([(x0 + (rx - 0.5) * math.cos(a), cy + (R - 0.5) * math.sin(a))
              for a in [TAU * k / 64 for k in range(65)]], 2.0, 2.0, 0.5)
    hoop.build(s, s)
    hoop.draw(img, IRON, shade=0.5, offset=(0.8, 1.2), blur=0.7, spec=0.55, gloss=22)
    # The mallet.
    mal = Forge()
    mal.bar([(118.0, 10.0), (76.0, 36.0)], 2.0, 2.4, 0.0)
    mal.build(s, s)
    mal.draw(img, TIMBER, shade=0.55, offset=(1.2, 1.7), blur=1.0, spec=0.12, gloss=14,
             tone=lambda x, y: 0.08 * math.sin(x * 0.9 + y * 1.4) * 0.5)
    mh = Forge()
    mh.dome(72.0, 38.5, 8.0, 0.0)
    mh.build(s, s)
    mh.draw(img, LEATHER, shade=0.6, offset=(1.3, 1.8), blur=1.1, spec=0.2, gloss=14,
            tone=lambda x, y: 0.06 * math.sin((x - y) * 1.6))
    wr = Forge()
    for k in range(3):
        a = math.radians(-60 + 60 * k)
        wr.bar([(72 + 8.2 * math.cos(a + 1.3), 38.5 + 8.2 * math.sin(a + 1.3)),
                (72 + 8.2 * math.cos(a + 1.3 + math.pi), 38.5 + 8.2 * math.sin(a + 1.3 + math.pi))], 0.7, 0.7, 7.0)
    wr.build(s, s)
    wr.draw(img, ROPE, shade=0.3, offset=(0.4, 0.6), blur=0.5, spec=0.1, gloss=14)
    return img.save("drum.png")


# --- Crossed axes ---------------------------------------------------------------------------------------------------
# axes.png, 128 x 128: two axes crossed (heads up, blades facing out), an iron boss over the crossing (a domed boss on a
# riveted round plate).

def axes():
    s, c = 128, 64.0
    img = Image(s, s)
    small_axe(img, (106.0, 112.0), (37.0, 34.0), 1, 0.82, 10801)
    small_axe(img, (22.0, 112.0), (91.0, 34.0), -1, 0.82, 10811)
    b = Forge()
    b.shape(lambda x, y: math.hypot(x - c, y - c + 4) - 17.0, (c - 18, c - 22, c + 18, c + 14), bevel=2.0, top=1.4)
    b.dome(c, c - 4, 10.5, 0.6)
    for k in range(8):
        a = math.radians(22.5 + 45 * k)
        b.dome(c + 14.0 * math.cos(a), c - 4 + 14.0 * math.sin(a), 1.6, 1.2)
    b.build(s, s)
    b.draw(img, IRON, shade=0.65, offset=(1.4, 2.0), blur=1.3, spec=0.65, gloss=24, tone=iron_tone(10821))
    rough = Noise(10822, 32, 32)
    paint(img, circle_pts(c, c - 4, 12.4, 90), lambda t: 0.9, RED_PAINT, 0.75,
          rough=lambda x, y: 0.4 * rough.fbm(x / 2, y / 2, 2))
    return img.save("axes.png")


# --- Brazier and fire -----------------------------------------------------------------------------------------------
# brazier.png, 128 x 128: an iron bowl on three legs, its rim (y 64) an ellipse with four short spikes, a band of rivets
# round it, glowing coals heaped in it. fire.png, 128 x 128: its fire, drawn to lie over the brazier at the same size and
# place: tongues of flame rising from the coals (their base at y 66, gone below y 70) to y 6.

def brazier():
    s, c, ry = 128, 64.0, 64.0
    img = Image(s, s)
    legs = Forge()
    for (ax, ay), (bx, by) in (((44.0, 82.0), (28.0, 118.0)), ((84.0, 82.0), (100.0, 118.0)),
                               ((64.0, 88.0), (64.0, 120.0))):
        legs.bar([(ax, ay), (bx, by)], 2.6, 1.9, 0.0)
        legs.dome(bx, by + 0.5, 3.4, 0.0)
    legs.build(s, s)
    legs.draw(img, IRON, shade=0.6, offset=(1.2, 1.7), blur=1.0, spec=0.5, gloss=22)
    bowl = Forge()
    bowl.shape(lambda x, y: max(sd_ellipse(x, y, c, ry, 38.0, 26.0), ry - y), (24, ry - 2, 104, ry + 27), bevel=2.0,
               top=1.0, bump=lambda x, y: 9.0 * math.sqrt(max(0.0, 1 - ((x - c) / 38.0) ** 2)))
    bowl.build(s, s)
    bowl.draw(img, IRON, shade=0.65, offset=(1.4, 2.0), blur=1.2, spec=0.5, gloss=20, depth=0.7,
              tone=iron_tone(10901, 14, 1.3))
    band = Forge()
    pts = [(c + 36.5 * math.cos(a), 72.0 + 9.5 * math.sin(a)) for a in [math.pi * k / 40 for k in range(41)]]
    band.bar(pts, 1.8, 1.8, 0.0)
    for k in range(1, 8):
        a = math.pi * k / 8
        band.dome(c + 36.5 * math.cos(a), 72.0 + 9.5 * math.sin(a), 1.5, 1.2)
    band.build(s, s)
    band.draw(img, IRON, shade=0.45, offset=(0.7, 1.0), blur=0.6, spec=0.6, gloss=22)
    # The coals: an ember glow in the bowl's mouth, dark lumps over it.
    for y in range(int(ry - 8), int(ry + 8)):
        for x in range(26, 102):
            d = sd_ellipse(x + 0.5, y + 0.5, c, ry, 36.0, 6.5)
            a = cover(d, 1.0)
            if a > 0:
                g = math.exp(-((x + 0.5 - c) / 26.0) ** 2)
                img.over(y * s + x, mix((0.35, 0.05, 0.02), (1.0, 0.55, 0.15), g), a)
    coal = Forge()
    rng = random.Random(10902)
    for k in range(16):
        cx = c + rng.uniform(-30, 30)
        cyy = ry + rng.uniform(-4, 3)
        if sd_ellipse(cx, cyy, c, ry, 33.0, 5.0) < 0:
            coal.dome(cx, cyy, rng.uniform(2.4, 4.2), 0.0)
    coal.build(s, s)
    coal.draw(img, BLACK, shade=0.0, spec=0.25, gloss=14,
              tone=lambda x, y: 0.0)
    rim = Forge()
    rim.bar([(c + 38.0 * math.cos(a), ry + 7.0 * math.sin(a)) for a in [TAU * k / 80 for k in range(81)]], 2.4, 2.4,
            0.0)
    for k, a in enumerate((200.0, 250.0, 290.0, 340.0)):
        ar = math.radians(a)
        px, py = c + 38.0 * math.cos(ar), ry + 7.0 * math.sin(ar)
        rim.spike((c + 46.0 * math.cos(ar), py - 12.0), (px, py), 3.0, z=0.5)
    rim.build(s, s)
    rim.draw(img, IRON, shade=0.5, offset=(0.9, 1.3), blur=0.8, spec=0.6, gloss=22)
    lighten_in(img, c, ry - 2, 14.0, 0.25, EMBER_C, cut=40)
    return img.save("brazier.png")


def fire():
    s = 128
    img = Image(s, s)
    f = Fire(s, s, 10951)
    rng = random.Random(10952)
    for k in range(9):
        bx = 34.0 + 7.5 * k + rng.uniform(-2, 2)
        mid = 1 - abs(k - 4) / 5.0
        hgt = 22 + 40 * mid + rng.uniform(-5, 5)
        sway = rng.uniform(-9, 9)
        pts = bezier((bx, 68.0), (bx + sway * 0.2, 68 - hgt * 0.35), (bx - sway * 0.7, 68 - hgt * 0.7),
                     (bx + sway, 68 - hgt), 16)
        w0 = 5.0 + 3.0 * mid
        f.stroke(pts, lambda t, w0=w0: w0 * (1 - t) ** 0.75 + 0.4, lambda t: 1.0 - 0.8 * t, rag=0.35, grain=4.0)
    f.stroke([(64.0, 70.0), (64.0, 44.0)], lambda t: 14 * (1 - t) ** 0.6, lambda t: 1.0, rag=0.25)
    f.render(img, halo=3.4, halo_a=0.45)
    for y in range(s):
        k = 1 - smoothstep(64.0, 70.0, y + 0.5)
        if k < 1:
            for x in range(s):
                img.a[y * s + x] *= k
    return img.save("fire.png")


# --- Small lights ---------------------------------------------------------------------------------------------------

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
    return star(64, 16.0, 2.4, (0.3, 7.0), rays=0.9, diag=0.35, cut=30.5).save("spark.png")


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

def plate(material, outer, w=128, h=32, bevel=2.2, tone=None, rim=None, rim_w=1.6, glow=0.0, glow_col=EMBER_C,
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
                img.lighten(i, mix(glow_col, (1, 1, 1), 0.45), glow * 0.85 * cover(e - 0.35, 0.6))
    if rim:
        b = Metal()
        b.shape(lambda x, y: max(outer(x, y), -(outer(x, y) + rim_w)), (0, 0, w, h), bevel=0.8, top=0.8, z=0.3)
        b.build(w, h)
        b.draw(img, rim, shade=0.35, offset=(0.5, 0.8), blur=0.6, spec=0.5, gloss=22)
    return img


# The tab: a war banner laid flat, its left end cut in a swallow tail (a notch to x 13 at the middle), its right end
# square. Blood red with a black band along its top and bottom.
TAB_PTS = [(1.0, 1.0), (127.0, 1.0), (127.0, 31.0), (1.0, 31.0), (13.0, 16.0)]
TAB_OUTER = poly(TAB_PTS)[0]


def tabs():
    cloth = Noise(11001, 32, 8)

    def stripe(y):
        return smoothstep(5.2, 4.4, y) + smoothstep(26.8, 27.6, y)

    def tone(x, y, lift=0.0):
        return lift + 0.03 * cloth.fbm(x / 4, y / 4, 2) - 0.07 * (y - 16) / 16

    for name, rim, rim_w, glow, lift in (("tab.png", IRON, 1.2, 0.0, 0.0), ("tab_selected.png", IRON, 2.0, 0.7, 0.05)):
        img = plate(BLOOD, TAB_OUTER, tone=lambda x, y, lift=lift: tone(x, y, lift), rim=None)
        # The black bands, as dyed cloth: the red pulled to black, keeping its shading.
        for y in range(32):
            k = stripe(y + 0.5)
            if k <= 0:
                continue
            for x in range(128):
                i = y * 128 + x
                if img.a[i] > 0:
                    img.lighten(i, mix((0.02, 0.016, 0.014), (img.r[i], img.g[i], img.b[i]), 0.18), 0.92 * k)
        if glow:
            for y in range(32):
                for x in range(128):
                    i = y * 128 + x
                    if img.a[i] <= 0:
                        continue
                    d = -TAB_OUTER(x + 0.5, y + 0.5)
                    e = abs(d - rim_w - 1.8)
                    img.lighten(i, EMBER_C, glow * 0.3 * math.exp(-(e / 2.0) ** 2))
                    img.lighten(i, mix(EMBER_C, (1, 1, 1), 0.35), glow * 0.85 * cover(e - 0.35, 0.6))
        b = Metal()
        b.shape(lambda x, y: max(TAB_OUTER(x, y), -(TAB_OUTER(x, y) + rim_w)), (0, 0, 128, 32), bevel=0.8, top=0.8,
                z=0.3)
        b.build(128, 32)
        b.draw(img, rim, shade=0.35, offset=(0.5, 0.8), blur=0.6, spec=0.6, gloss=22)
        img.save(name)


BUTTON_OUTER = convex_sdf([(0.5, 8.0), (8.0, 0.5), (120.0, 0.5), (127.5, 8.0), (127.5, 24.0), (120.0, 31.5),
                           (8.0, 31.5), (0.5, 24.0)])[0]


def buttons():
    def rows(y):
        # Two facets meeting a little above the middle: the upper one catching the light. Same in every column.
        return -0.1 * (y - 16) / 16 + 0.05 * smoothstep(13.0, 12.0, y)

    for name, material, lift, rim_w, line in (("button.png", BLOOD, 0.0, 2.4, 0.5),
                                              ("button_plain.png", IRON, -0.02, 1.6, 0.0),
                                              ("button_danger.png", BLOOD, -0.14, 1.6, 0.0)):
        img = plate(material, BUTTON_OUTER, tone=lambda x, y, lift=lift: rows(y) + lift, rim=IRON, rim_w=rim_w,
                    dark_bevel=0.4, glow=line, glow_col=EMBER_C, halo=1.4)
        g = Metal()
        for cx in (6.2, 121.8):
            g.dome(cx, 16.0, 2.4, 1.0)
        g.build(128, 32)
        g.draw(img, IRON, shade=0.45, offset=(0.4, 0.6), blur=0.5, spec=0.7, gloss=26)
        img.save(name)


# --- Light for the engine and the theme -----------------------------------------------------------------------------

def trail():
    w, h = 128, 32
    img = white(w, h)
    n1, n2 = Noise(11101, 16, 8), Noise(11102, 32, 8)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            u = X / w
            cy = 16 + 1.5 * u * n1.fbm(X / 12, 1.5, 2)
            sig = 6.5 * (1 - 0.5 * u)
            v = math.exp(-((Y - cy) / sig) ** 2)
            streak = 0.75 + 0.25 * n2.fbm(X / 16, Y / 1.5, 2)
            core = math.exp(-((Y - cy) / (sig * 0.35)) ** 2)
            a = (1 - u) ** 1.3 * (v * streak + 0.5 * core * (1 - u))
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
                dd = math.hypot(X - c, Y - 8.0)
                a += cover(dd - 2.4, 0.7) + 0.35 * math.exp(-(dd / 3.0) ** 2)
            img.a[y * w + x] = clamp(a)
    return img.save("line.png")


def edge():
    w, h = 64, 16
    img = white(w, h)
    n1, n2 = Noise(11201, 16, 4), Noise(11202, 32, 8)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            depth = 5.5 + 3.0 * n1.fbm(X / 4, 0.5, 2)
            a = clamp(1 - Y / depth) ** 1.4 * (0.8 + 0.2 * n2.fbm(X / 2, Y / 2, 2))
            a += 0.25 * math.exp(-(Y / (depth * 1.4)) ** 2)
            img.a[y * w + x] = clamp(a) * (1 - smoothstep(10.0, 15.5, Y))
    return img.save("edge.png")


def shock():
    s = 256
    img = white(s, s)
    n = Noise(11301, 64, 1)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5 - 128, y + 0.5 - 128
            d = math.hypot(X, Y)
            ang = math.atan2(Y, X)
            r = 104.0 + 2.0 * n.at(ang / TAU * 64, 0.5)
            a = math.exp(-((d - r) / 5.0) ** 2) + 0.4 * math.exp(-((d - r + 10) / 14.0) ** 2) * (d < r)
            a += 0.12 * math.exp(-((d - r + 34) / 26.0) ** 2) * (d < r)
            img.a[y * s + x] = clamp(a) * (1 - smoothstep(118.0, 126.0, d))
    return img.save("shock.png")


def dust():
    s = 64
    img = white(s, s)
    rng = random.Random(11401)
    blobs = [(32 + rng.uniform(-9, 9), 33 + rng.uniform(-6, 6), rng.uniform(8, 12)) for _ in range(6)]
    n = Noise(11402, 16, 16)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            v = sum(math.exp(-(math.hypot(X - bx, Y - by) / r) ** 2) for bx, by, r in blobs) / 2.2
            v *= 0.75 + 0.35 * n.fbm(X / 4, Y / 4, 3)
            d = math.hypot(X - 32, Y - 32)
            img.a[y * s + x] = clamp(v) * 0.9 * (1 - smoothstep(24.0, 30.5, d))
    return img.save("dust.png")


def gash():
    w, h = 32, 128
    img = white(w, h)
    n1, n2 = Noise(11501, 8, 8), Noise(11502, 4, 16)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            cx = 16 + 1.2 * n1.at(3.5, Y / 16)
            core = 1.6 + 0.6 * n2.at(1.5, Y / 8)
            d = abs(X - cx)
            a = cover(d - core, 0.8) + 0.55 * math.exp(-(d / 4.5) ** 2) + 0.15 * math.exp(-(d / 9.0) ** 2)
            img.a[y * w + x] = clamp(a) * (1 - smoothstep(12.0, 15.5, d))
    return img.save("gash.png")


# --- Engine art -----------------------------------------------------------------------------------------------------
# beam.png, 64 x 256, tiled down: a rough-hewn charred timber beam (x 5 to 57) bound by a black iron band every 128 (y 40
# and 168), three rivets on each. spike.png, 32 x 128: one black iron spike, its tip at the top (y 1), its root running
# off the bottom through an iron collar. chip.png, 32: a splinter of split timber, fresh pale wood with a charred side.

def beam():
    w, h = 64, 256
    img = Image(w, h)
    tone, bump = timber_tone(11601, 256, False, 1.1)
    b = Forge()
    b.shape(lambda x, y: sd_box(x, y, 31, 128, 26, 200, 0.0), (4, -80, 58, 336), bevel=3.5, top=1.6,
            bump=lambda x, y: bump(x * 0.5, y) * 1.5)
    b.build(w, h)
    b.draw(img, TIMBER, shade=0.55, offset=(1.2, 1.6), blur=1.1, spec=0.12, gloss=14, gain=1.1,
           tone=lambda x, y: tone(x * 0.5, y))
    m = Forge()
    for k in range(-1, 3):
        cy = 40 + 128 * k
        m.shape(lambda x, y, cy=cy: sd_box(x, y, 31, cy, 28.0, 7.5, 1.0), (2, cy - 9, 60, cy + 9), bevel=1.4,
                top=1.3, z=0.6)
        for rx in (12.0, 31.0, 50.0):
            m.dome(rx, cy, 2.3, 1.5)
    m.build(w, h)
    m.draw(img, IRON, shade=0.55, offset=(1.0, 1.4), blur=0.9, spec=0.55, gloss=22, tone=iron_tone(11602))
    return img.save("beam.png")


def spike_art():
    w, h = 32, 128
    img = Image(w, h)
    m = Forge()
    m.spike((16.0, 1.0), (16.0, 136.0), 9.5, ridge=0.5)
    m.build(w, h)
    m.draw(img, IRON, shade=0.0, spec=0.65, gloss=24, tone=iron_tone(11701, 12))
    c = Forge()
    c.shape(lambda x, y: sd_box(x, y, 16, 118, 11.0, 5.0, 1.5), (4, 112, 28, 124), bevel=1.5, top=1.3)
    c.dome(16.0, 118.0, 2.2, 1.3)
    c.build(w, h)
    c.draw(img, IRON, shade=0.55, offset=(0.9, 1.3), blur=0.8, spec=0.55, gloss=22)
    return img.save("spike.png")


def chip():
    s = 32
    img = Image(s, s)
    pts = [(4.5, 25.0), (8.0, 21.5), (14.0, 17.0), (21.0, 11.0), (27.5, 5.0), (26.0, 9.0), (24.5, 12.5),
           (18.0, 18.5), (11.0, 24.0), (6.5, 27.0)]
    m = Forge()
    sdf, bx = poly(pts)
    m.shape(sdf, bx, bevel=1.4, top=1.0, ridge=0.25)
    m.build(s, s)
    m.draw(img, FRESH, shade=0.6, offset=(0.8, 1.2), blur=0.8, spec=0.15, gloss=14,
           tone=lambda x, y: 0.1 * math.sin((x + y) * 2.4) - 0.5 * smoothstep(-2.5, -0.5, -polyline_dt(
               pts[5:] + pts[:1], x, y)[0]))
    return img.save("chip.png")


# --- The axe --------------------------------------------------------------------------------------------------------
# axe.png, 256 x 256: a giant orc war axe as it strikes. Its haft (a charred timber pole bound in leather near the top)
# runs up off the file's top middle; at the bottom a broad crescent head of black iron spans the file (its horns up at
# x 16 and 240, y 146), its cutting edge, ground bright, curving down to y 245; an iron socket with langets and two
# rivets where the haft enters, a blood-red war-paint band across the blade.

AXE_LOWER = bezier((16.0, 146.0), (48.0, 278.0), (208.0, 278.0), (240.0, 146.0), 40)
AXE_UPPER = bezier((240.0, 146.0), (196.0, 176.0), (60.0, 176.0), (16.0, 146.0), 40)


def axe():
    s = 256
    img = Image(s, s)
    tone, bump = timber_tone(11801, 256, False, 1.0)
    hf = Forge()
    hf.shape(lambda x, y: sd_box(x, y, 128, 80, 8.0, 140, 0.0), (119, -70, 137, 230), bevel=5.0, top=2.5, bump=bump)
    hf.build(s, s)
    hf.draw(img, TIMBER, shade=0.6, offset=(1.5, 2.0), blur=1.3, spec=0.12, gloss=14, gain=1.0,
            tone=lambda x, y: tone(x * 1.5, y))
    gr = Forge()
    for k in range(13):
        y0 = 18.0 + 5.0 * k
        gr.bar([(119.5, y0 + 3.5), (136.5, y0 - 1.5)], 2.9, 2.9, 0.0)
    gr.build(s, s)
    gr.draw(img, LEATHER, shade=0.55, offset=(0.8, 1.2), blur=0.8, spec=0.2, gloss=16)
    blade = AXE_LOWER + AXE_UPPER[1:-1]
    bsdf, bbox = poly(blade)
    f = Forge()
    f.shape(bsdf, bbox, bevel=5.0, top=2.0, ridge=0.04, bump=None)
    f.build(s, s)
    f.draw(img, IRON, shade=0.7, offset=(2.0, 2.8), blur=1.8, spec=0.5, gloss=20, gain=1.15,
           tone=iron_tone(11802, 20, 1.6))
    st = Forge()
    st.shape(lambda x, y: max(bsdf(x, y), polyline_dt(AXE_LOWER, x, y)[0] - 12.0), bbox, bevel=4.0, top=1.6, z=2.0)
    st.build(s, s)
    st.draw(img, STEEL, shade=0, spec=0.75, gloss=28, gain=1.1)
    # A war-paint band following the edge.
    rough = Noise(11803, 32, 32)
    band = bezier((40.0, 176.0), (70.0, 236.0), (186.0, 236.0), (216.0, 176.0), 30)
    paint(img, band, lambda t: 3.2 * math.sin(math.pi * clamp(t * 0.96 + 0.02)) ** 0.4, RED_PAINT, 0.9,
          rough=lambda x, y: 1.0 * rough.fbm(x / 3, y / 3, 2))
    sk = Forge()
    sk.shape(lambda x, y: sd_box(x, y, 128, 170, 15.0, 22.0, 3.0), (113, 148, 143, 192), bevel=2.5, top=2.0, z=1.0)
    for sx in (-1, 1):
        sk.shape(lambda x, y, sx=sx: sd_box(x, y, 128 + sx * 6.5, 132, 2.6, 18.0, 1.5), (118, 112, 138, 152),
                 bevel=1.0, top=1.2, z=1.5)
    sk.dome(128.0, 160.0, 4.0, 2.5)
    sk.dome(128.0, 180.0, 4.0, 2.5)
    sk.dome(128.0, 120.0, 2.0, 2.8)
    sk.build(s, s)
    sk.draw(img, IRON, shade=0.6, offset=(1.3, 1.8), blur=1.1, spec=0.6, gloss=22, tone=iron_tone(11804))
    return img.save("axe.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "frame.png": (32, 256), "frame_outer.png": (32, 256), "top.png": (256, 64),
         "base.png": (128, 16), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64), "corner_bl.png": (64, 64),
         "corner_br.png": (64, 64), "crest.png": (128, 128), "glow.png": (128, 128), "drum.png": (128, 128),
         "axes.png": (128, 128), "brazier.png": (128, 128), "fire.png": (128, 128), "ember.png": (32, 32),
         "mote.png": (32, 32), "glint.png": (32, 32), "tab.png": (128, 32), "tab_selected.png": (128, 32),
         "button.png": (128, 32), "button_plain.png": (128, 32), "button_danger.png": (128, 32), "edge.png": (64, 16),
         "line.png": (64, 16), "beam.png": (64, 256), "spike.png": (32, 128), "shock.png": (256, 256),
         "dust.png": (64, 64), "axe.png": (256, 256), "trail.png": (128, 32), "gash.png": (32, 128),
         "spark.png": (64, 64), "chip.png": (32, 32)}

WHITE = ["glow.png", "ember.png", "mote.png", "glint.png", "spark.png", "trail.png", "edge.png", "line.png",
         "shock.png", "dust.png", "gash.png"]


def check_white(name):
    w, h, px = read_rgba(name)
    worst = max(255 - min(p[0], p[1], p[2]) for p in px)
    ok = worst == 0
    print("  white %-16s darkest channel %d below white%s" % (name, worst, "" if ok else "  <-- FAILS"))
    return ok


def check():
    ok = check_files()
    for name, ways in (("body.png", (True, False)), ("frame.png", (False,)), ("frame_outer.png", (False,)),
                       ("beam.png", (False,)), ("gash.png", (False,)), ("top.png", (True,)), ("base.png", (True,)),
                       ("line.png", (True,)), ("edge.png", (True,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "glow.png", "drum.png", "axes.png", "brazier.png", "fire.png", "mote.png", "glint.png",
                 "corner_tl.png", "corner_tr.png", "corner_bl.png", "corner_br.png", "spark.png", "ember.png",
                 "shock.png", "dust.png", "chip.png"):
        ok &= check_edges(name)
    for name, sides in (("top.png", ("left", "right")), ("base.png", ("left", "right")),
                        ("frame.png", ("top", "bottom")), ("frame_outer.png", ("top", "bottom")),
                        ("beam.png", ("top", "bottom")), ("gash.png", ("top", "bottom")), ("spike.png", ("bottom",)),
                        ("axe.png", ("top",)), ("trail.png", ("left",)), ("line.png", ("left", "right")),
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
    good = lu < 0.14 and cov > 0.99 and all(abs(col[c] - BODY_MEAN[c]) < 0.01 for c in range(3))
    print("  body.png  mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
        col[0], col[1], col[2], lu, cov, "" if good else "  <-- FAILS"))
    ok &= good
    for name in ("tab.png", "tab_selected.png", "button_plain.png", "button.png", "button_danger.png"):
        col, lu, cov = stats(name)
        good = lu < 0.32 and cov > 0.85
        print("  plate %-17s mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
            name, col[0], col[1], col[2], lu, cov, "" if good else "  <-- FAILS"))
        ok &= good
    # The trail is brightest at its left end and gone by its right.
    w, h, px = read_rgba("trail.png")
    left, right = max(px[y * w + 2][3] for y in range(h)), max(px[y * w + w - 1][3] for y in range(h))
    good = left > 200 and right == 0
    print("  trail.png left end alpha %d, right end %d%s" % (left, right, "" if good else "  <-- FAILS"))
    ok &= good
    # The spike's tip at the top, its root off the bottom; the axe's haft off the top middle, its edge at the bottom.
    w, h, px = read_rgba("spike.png")
    tip = min(y for y in range(h) if max(px[y * w + 15][3], px[y * w + 16][3]) > 64)
    root = px[(h - 1) * w + 16][3]
    good = tip <= 6 and root == 255
    print("  spike.png tip at row %d, root alpha %d at the bottom%s" % (tip, root, "" if good else "  <-- FAILS"))
    ok &= good
    w, h, px = read_rgba("axe.png")
    haft = px[128][3]
    low = max(y for y in range(h) if px[y * w + 128][3] > 128)
    good = haft == 255 and low >= 236
    print("  axe.png haft alpha %d at the top middle, edge down to row %d%s" % (haft, low, "" if good else "  <-- FAILS"))
    ok &= good
    return ok


PREVIEWS = ["crest.png", "drum.png", "axes.png", "brazier.png", "axe.png", "corner_tl.png"]

MAKERS = [body, frame, top, base, corners, crest, glow, drum, axes, brazier, fire, mote, glint, ember, tabs, buttons,
          trail, line, edge, shock, dust, gash, beam, spike_art, chip, axe, spark]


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
