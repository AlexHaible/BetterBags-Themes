#!/usr/bin/env python3
# Makes the Races - Tauren theme's art (a BetterBags Next theme): Thunder Bluff at golden hour. Per the Warcraft wiki
# (warcraft.wiki.gg: Thunder Bluff, Tauren, Earth Mother, Mulgore, Kodo; read 2026-11-17): "four towering mesas", "long
# bridges of wood and rope", "tents, longhouses, colorfully painted totems, and spirit lodges", "the totem poles of the
# tauren people represent a link to their past", "a branch with feathers, beads, and bits of bone tied around it",
# "leather or hide", "predominantly brown", the Earth Mother whose eyes are the sun (An'she) and the White Lady (Mu'sha),
# kodos "a large horn that sprouts from their nose". The palette, the painted patterns and the emblem are this theme's own
# design in that spirit: no game crest or art is copied, and no hanging cloth or banners. A body of tanned hide with
# faint painted bands; down the inner side a carved, painted wooden pole lashed with leather thong (the same pole the
# opening's totem rises as); a lintel along the top painted with stepped triangles; a lashed lower pole; solid lashed
# joints for corners; the emblem, the sun and the moon (the Earth Mother's eyes) under a pair of carved horns; a
# windmill with hide-sailed blades; a horned kodo skull; hide tabs on a wooden end; wood, plain and ochre buttons. The
# engine's art (Stampede: a totem pole rises and the hide stretches from it; a herd of spirit kodos tramples it into
# dust): the totem shaft and its carved bird cap, a leather lace, a dust puff, a band of sun, a four-frame galloping
# kodo, a streak, and a bank of dust. Light (glow, ember, mote, glint, line, edge, dust, sun, trail, settle, kodo) is
# white, its shape in the alpha, so the theme tints it. Lit from the top left, supersampled at the edges. Every random
# source is seeded: runs are byte-identical. Standard library only; the shared drawing helpers (PNG, height fields,
# checks) are tools/next_undead.py's, copied. Run from the addon's root:
#   python3 tools/next_tauren.py              (everything, then the checks)
#   python3 tools/next_tauren.py body crest   (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Tauren")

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



# --- Materials ------------------------------------------------------------------------------------------------------
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55: warm tanned hide, carved wood (and a lighter cut of
# it for the ornaments), red ochre, turquoise, bone, sun gold, thong leather, earth.

BODY_MEAN = (0.40, 0.285, 0.175)
HIDE = [(0.0, (0.09, 0.055, 0.03)), (0.3, (0.22, 0.14, 0.08)), (0.55, (0.40, 0.285, 0.175)),
        (0.8, (0.58, 0.43, 0.27)), (1.0, (0.78, 0.62, 0.42))]
WOOD = [(0.0, (0.05, 0.03, 0.016)), (0.3, (0.16, 0.095, 0.05)), (0.55, (0.34, 0.205, 0.105)),
        (0.8, (0.52, 0.33, 0.18)), (1.0, (0.76, 0.54, 0.32))]
WOODD = [(0.0, (0.03, 0.018, 0.01)), (0.3, (0.1, 0.06, 0.032)), (0.55, (0.22, 0.13, 0.07)),
         (0.8, (0.36, 0.23, 0.12)), (1.0, (0.58, 0.4, 0.24))]
OCHRE = [(0.0, (0.1, 0.03, 0.015)), (0.3, (0.34, 0.1, 0.05)), (0.55, (0.62, 0.24, 0.12)),
         (0.8, (0.82, 0.38, 0.2)), (1.0, (0.96, 0.58, 0.36))]
TURQ = [(0.0, (0.02, 0.1, 0.1)), (0.3, (0.07, 0.28, 0.28)), (0.55, (0.2, 0.6, 0.58)),
        (0.8, (0.4, 0.8, 0.76)), (1.0, (0.78, 0.97, 0.94))]
BONE = [(0.0, (0.17, 0.13, 0.09)), (0.3, (0.46, 0.39, 0.29)), (0.55, (0.76, 0.69, 0.54)), (0.8, (0.9, 0.85, 0.7)),
        (1.0, (1.0, 0.97, 0.87))]
GOLD = [(0.0, (0.2, 0.1, 0.02)), (0.3, (0.55, 0.32, 0.07)), (0.55, (0.9, 0.62, 0.2)), (0.8, (1.0, 0.82, 0.4)),
        (1.0, (1.0, 0.96, 0.75))]
LEATHER = [(0.0, (0.06, 0.035, 0.02)), (0.3, (0.2, 0.12, 0.065)), (0.55, (0.42, 0.27, 0.14)),
           (0.8, (0.62, 0.43, 0.24)), (1.0, (0.82, 0.62, 0.4))]
CREAM = [(0.0, (0.2, 0.16, 0.1)), (0.3, (0.52, 0.45, 0.32)), (0.55, (0.84, 0.76, 0.58)), (0.8, (0.95, 0.9, 0.74)),
         (1.0, (1.0, 0.98, 0.9))]
EARTH = [(0.0, (0.04, 0.025, 0.015)), (0.3, (0.12, 0.08, 0.05)), (0.55, (0.26, 0.18, 0.11)),
         (0.8, (0.42, 0.31, 0.2)), (1.0, (0.6, 0.47, 0.32))]
BRASS = WOODD
SHADE = (0.03, 0.017, 0.008)
SUN = (0.98, 0.76, 0.32)
OCH = (0.72, 0.30, 0.16)
TUR = (0.25, 0.68, 0.66)


# --- The kodo (kodo.png) --------------------------------------------------------------------------------------------
# 512 x 128: four square gallop frames side by side, a horned kodo running toward the LEFT: white, its alpha its light
# (a body at about half, the near legs and the head brighter, the far legs dim, a rim along every edge and a soft glow
# round it), so tinted spirit blue and drawn additively it reads as a glowing beast. Heavy shoulders and a hump, a big
# head carried low with a horn on its nose and two curving horns, four legs in four gallop poses (two-bone legs solved
# from where each foot lands), a short tail. Built from capsules and ellipses as signed distances.

def sd_capsule(x, y, ax, ay, bx, by, ra, rb):
    """A tapering capsule: radius ra at a, rb at b."""
    px, py, dx, dy = x - ax, y - ay, bx - ax, by - ay
    ll = dx * dx + dy * dy
    t = clamp((px * dx + py * dy) / ll) if ll > 1e-9 else 0.0
    return math.hypot(px - dx * t, py - dy * t) - lerp(ra, rb, t)


def ik2(hx, hy, fx, fy, l1, l2, bend):
    """Knee of a two-bone leg from hip to foot (bend +1 or -1 picks the side the knee points to); also the foot reached."""
    dx, dy = fx - hx, fy - hy
    full = math.hypot(dx, dy) or 1.0
    d = clamp(full, 1.0, l1 + l2 - 0.5)
    a = (l1 * l1 - l2 * l2 + d * d) / (2 * d)
    h = math.sqrt(max(l1 * l1 - a * a, 0.0))
    ux, uy = dx / full, dy / full
    mx, my = hx + ux * a, hy + uy * a
    return mx + bend * -uy * h, my + bend * ux * h, hx + ux * d, hy + uy * d


GROUND_Y = 116.0
# Foot place (dx, dy from the hip) per frame: 0 fully extended, 1 gathering, 2 fully gathered, 3 pushing off.
FRONT_STEP = [(-37, 33), (-12, 41), (-3, 33), (-25, 40)]
HIND_STEP = [(35, 36), (14, 30), (-8, 34), (22, 46)]
FAR_SHIFT = [(-5, 2), (-4, 3), (3, -2), (-6, 2)]
BOBS = [-2.5, 0.5, 2.0, -0.5]


def leg_sdf(hx, hy, fx, fy, front, wd):
    """A tapered two-bone leg: thick at the hip, thin at the fetlock, a small hoof; its joint bends forward on a front leg
    (the knee) and backward on a hind one (the hock)."""
    best = None
    for bend in (1, -1):
        kx, ky, ex, ey = ik2(hx, hy, fx, fy, 25.0, 24.0, bend)
        side = kx - (hx + ex) / 2
        if (front and side < 0) or (not front and side > 0):
            best = (kx, ky, ex, ey)
            break
    if best is None:
        best = ik2(hx, hy, fx, fy, 25.0, 24.0, 1)
    kx, ky, ex, ey = best
    thigh = lambda x, y: sd_capsule(x, y, hx, hy, kx, ky, wd * 1.2, wd * 0.8)
    shin = lambda x, y: sd_capsule(x, y, kx, ky, ex, ey, wd * 0.72, wd * 0.46)
    hoof = lambda x, y: sd_poly(x, y, [(ex - 3.6, ey - 1.5), (ex + 3.0, ey - 1.5), (ex + 3.6, ey + 3.4), (ex - 4.6, ey + 3.4)])
    return lambda x, y: min(thigh(x, y), shin(x, y), hoof(x, y))


def kodo_parts(k):
    """(near, far): signed distances of the kodo's near-side parts and of its far legs."""
    bob = BOBS[k]
    fx_, fy_ = FRONT_STEP[k]
    hx_, hy_ = HIND_STEP[k]
    sx, sy = FAR_SHIFT[k]
    far = [leg_sdf(58.0, 70.0 + bob, 58.0 + fx_ + sx, min(70.0 + bob + fy_ + sy, GROUND_Y - 4), True, 7.0),
           leg_sdf(98.0, 70.0 + bob, 98.0 + hx_ - sx, min(70.0 + bob + hy_ + sy, GROUND_Y - 4), False, 7.6)]
    near = [leg_sdf(47.0, 71.0 + bob, 47.0 + fx_, min(71.0 + bob + fy_, GROUND_Y - 4), True, 8.0),
            leg_sdf(90.0, 71.0 + bob, 90.0 + hx_, min(71.0 + bob + hy_, GROUND_Y - 4), False, 8.6)]
    near.append(lambda x, y: min(sd_ellipse(x, y, 70.0, 56.0 + bob, 37.0, 21.0), sd_ellipse(x, y, 54.0, 46.0 + bob, 21.0, 18.0),
                                 sd_ellipse(x, y, 96.0, 58.0 + bob, 17.0, 17.0)))
    near.append(lambda x, y: min(sd_capsule(x, y, 110.0, 50.0 + bob, 119.0, 56.0 + bob + 3 * math.sin(k * 1.7), 2.4, 1.6),
                                 sd_ellipse(x, y, 120.5, 60.0 + bob, 3.4, 5.4)))
    hb = bob * 0.6 + 2.0
    near.append(lambda x, y: sd_capsule(x, y, 46.0, 52.0 + bob, 27.0, 67.0 + hb, 15.0, 12.0))
    near.append(lambda x, y: min(sd_poly(x, y, [(34.0, 51.0 + hb), (22.0, 53.0 + hb), (9.0, 65.0 + hb), (7.0, 75.0 + hb),
                                                (15.0, 82.0 + hb), (30.0, 83.0 + hb), (41.0, 76.0 + hb)]),
                                 sd_ellipse(x, y, 28.0, 67.0 + hb, 15.0, 15.0)))
    near.append(lambda x, y: sd_poly(x, y, [(13.0, 62.0 + hb), (6.0, 54.0 + hb), (2.5, 46.0 + hb), (10.0, 55.0 + hb), (17.0, 59.0 + hb)]))

    def horn(pts, w0):
        n = len(pts) - 1

        def f(x, y):
            d = 99.0
            for i in range(n):
                d = min(d, sd_capsule(x, y, pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1],
                                      lerp(w0, 0.8, i / n), lerp(w0, 0.8, (i + 1) / n)))
            return d
        return f

    near.append(horn([(33.0, 54.0 + hb), (35.0, 43.0 + hb), (29.0, 33.0 + hb), (20.0, 27.0 + hb), (14.0, 28.0 + hb)], 5.0))
    near.append(horn([(39.0, 55.0 + hb), (45.0, 46.0 + hb), (43.0, 36.0 + hb), (35.0, 29.0 + hb), (29.0, 28.0 + hb)], 4.2))
    # The fringe: spiky points along the hump's top and under the jaw.
    for i in range(7):
        bx = 33.0 + i * 4.6
        by = 46.0 + bob - 18.0 * math.sqrt(max(0.0, 1 - ((bx - 54.0) / 21.0) ** 2)) + 3.0
        near.append((lambda x, y, bx=bx, by=by: sd_poly(x, y, [(bx - 3.0, by), (bx + 3.0, by), (bx + 5.0, by - 7.0 - (i % 2) * 2.5)])))
    for i in range(4):
        bx = 14.0 + i * 5.5
        by = 82.0 + hb + 1.0
        near.append((lambda x, y, bx=bx, by=by, i=i: sd_poly(x, y, [(bx - 2.6, by - 2.0), (bx + 2.6, by - 2.0), (bx - 2.0, by + 6.5 + (i % 2) * 2.0)])))
    return near, far


def kodo():
    fw, fh = 128, 128
    W = 512
    img = white(W, fh)
    for k in range(4):
        near, far = kodo_parts(k)
        ox = k * fw
        hb = BOBS[k] * 0.6 + 2.0
        for y in range(fh):
            for x in range(fw):
                X, Y = x + 0.5, y + 0.5
                dn = min(f(X, Y) for f in near)
                df = min(f(X, Y) for f in far)
                if dn > 9 and df > 9:
                    continue
                cn = cover(dn, 1.0)
                cf = cover(df, 1.0)
                # near wins over the far legs, which are dimmer
                b = cn + (1 - cn) * 0.55 * cf
                d = min(dn, df + 0.0)
                grad = clamp(0.62 - 0.3 * ((X + Y) - 110.0) / 110.0, 0.3, 0.8)
                fill = grad * b
                dd = dn if cn > 0.5 else d
                inner = 0.45 * smoothstep(-3.0, 0.0, d) * (cn + (1 - cn) * 0.55 * cf)
                glow = 0.4 * math.exp(-max(d, 0.0) / 2.3) * (1 - clamp(cover(d, 1.0)))
                a = clamp(fill + inner + glow)
                a *= (1 - smoothstep(58.0, 63.5, abs(X - 64.0))) * (1 - smoothstep(58.0, 63.5, abs(Y - 64.0)))
                e = math.hypot(X - 19.0, Y - (67.0 + hb))
                a = clamp(a - 0.55 * cover(e - 1.4, 0.8))
                img.a[y * W + ox + x] = a
    return img.save("kodo.png")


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


# --- Body -----------------------------------------------------------------------------------------------------------
# The body, 256 x 256, opaque, tiled both ways: tanned hide stretched on its frame: a soft leather grain, broad faint
# patches darker and lighter, fine creases, pores, and two very faint painted bands (a stepped zigzag in faded ochre over
# a thin turquoise line) far apart so items read over it. Everything repeats over the tile. Rescaled to BODY_MEAN.

def body():
    s = 256
    gn = Noise(30101, 32, 32)
    pore = Noise(30102, 128, 128)
    broad = Noise(30103, 4, 4)
    patch = Noise(30104, 8, 8)
    crease = Noise(30105, 16, 16)
    H = [0.0] * (s * s)
    T = [0.0] * (s * s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            cr = 1.0 - abs(crease.fbm(X / 16, Y / 16, 3))
            cr = smoothstep(0.82, 1.0, cr)
            H[y * s + x] = 0.35 * gn.fbm(X / 8, Y / 8, 3) + 0.22 * pore.at(X / 2, Y / 2) - 0.28 * cr
            T[y * s + x] = 0.14 * patch.fbm(X / 32, Y / 32, 2) + 0.08 * broad.fbm(X / 64, Y / 64, 2) - 0.03 * cr
    base = []
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            gx = (H[y * s + (x + 1) % s] - H[y * s + (x - 1) % s]) * 0.5
            gy = (H[((y + 1) % s) * s + x] - H[((y - 1) % s) * s + x]) * 0.5
            n = norm3(-gx * 1.0, -gy * 1.0, 1.0)
            t = 0.55 + (dot_l(n) - LIGHT[2]) * 0.8 + T[y * s + x]
            col = ramp(HIDE, t)
            sp = 0.012 * dot_h(n) ** 12
            col = (col[0] + sp, col[1] + sp * 0.9, col[2] + sp * 0.7)
            # Faint painted bands: a zigzag of faded ochre triangles over a thin turquoise line.
            for yc in (58.0, 186.0):
                dy = Y - yc
                if -9 < dy < 9:
                    u = abs(((X % 32.0) - 16.0)) / 16.0
                    zig = 1.0 if (-6.0 < dy < -6.0 + 9.0 * (1 - u)) else 0.0
                    col = mix(col, (0.62, 0.3, 0.17), 0.14 * zig)
                    col = mix(col, (0.28, 0.5, 0.48), 0.16 * cover(abs(dy - 5.0) - 0.7, 0.8))
            base.append(col)
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    nn = s * s
    for c in range(3):
        k = BODY_MEAN[c] / (sum(b[c] for b in base) / nn)
        chans[c][:] = [b[c] * k for b in base]
    return img.save("body.png")


# --- The carved pole ------------------------------------------------------------------------------------------------
# One carved, painted pole for the frame, its outer side and the totem: a round log (centre cx, half width hw, tiled down
# every 256) with grain; a thong lashing with a bead at y 0 and 128; between them a chevron band painted ochre, cream
# and turquoise (y 22 to 52 of each 128) and a stacked carved face (y 68 to 118): a brow ridge, two ringed eyes, a beak.
# POLE is the log's profile: top * sqrt(1 - (dx / hw)^2), a half round.

def pole_art(w, h, cx, hw, seed, flip=False, hem=False, faces=True):
    c = Ctx(w, h, flip)
    top = hw * 0.62
    tone, bump0 = wood_tone(seed, w, h)
    f = Forge()
    f.shape(lambda x, y: sd_box(x, y, cx, 128.0, hw, 400.0, 0.0), (cx - hw, -80, cx + hw, 336), bevel=hw, top=top,
            bump=bump0)
    s = hw / 18.0
    if faces:
        for base_y in (0.0, 128.0, 256.0):
            fy = base_y + 94.0
            # brow, eyes' rings, the beak and its ridge: raised on the log
            f.bar([(cx - 13 * s, fy - 9 * s), (cx, fy - 13 * s), (cx + 13 * s, fy - 9 * s)], 1.7 * s, 1.7 * s, top + 0.6)
            for ex in (-7.5, 7.5):
                f.shape(lambda x, y, ex=ex, fy=fy: abs(math.hypot(x - cx - ex * s, y - fy + 3 * s) - 4.8 * s) - 1.1 * s,
                        (cx + ex * s - 8 * s, fy - 3 * s - 8 * s, cx + ex * s + 8 * s, fy - 3 * s + 8 * s), bevel=0.8,
                        top=1.2, z=top + 0.5)
            f.spike((cx, fy + 14 * s), (cx, fy - 4 * s), 3.4 * s, z=top + 0.4, ridge=0.8)
    f.tile(None, 256)
    c.draw(f, WOOD, tone=tone, shade=0.5, offset=(1.2, 1.5), blur=1.0, spec=0.3, gloss=18, gain=1.15)
    # Paint: chevrons, the face's colours, the pole's end bands.
    for base_y in (0.0, 128.0, 256.0):
        y1, y2 = base_y + 22.0, base_y + 54.0

        def chev(x, y, y1=y1, y2=y2):
            if not (y1 < y < y2) or abs(x - cx) > hw:
                return 0.0
            v = (y - y1) + abs(x - cx) * 0.55
            m = v % 9.0
            return 1.0 if m < 4.5 else 0.0

        def chev_col(x, y, y1=y1):
            v = (y - y1) + abs(x - cx) * 0.55
            return int(v // 9.0) % 3

        for ci, col in enumerate((OCH, CREAM[2][1], TUR)):
            c.tint(lambda x, y, ci=ci, chev=chev, chev_col=chev_col: chev(x, y) if chev_col(x, y) == ci else 0.0, col,
                   0.92, box=(cx - hw, y1, cx + hw, y2))
        # edges of the band: dark thin lines
        for ey in (y1, y2):
            c.tint(lambda x, y, ey=ey: cover(abs(y - ey) - 0.9, 0.7) if abs(x - cx) < hw else 0.0, (0.09, 0.05, 0.03),
                   0.9, box=(cx - hw, ey - 3, cx + hw, ey + 3))
        if faces:
            fy = base_y + 94.0
            for ex in (-7.5, 7.5):
                c.tint(lambda x, y, ex=ex, fy=fy: cover(math.hypot(x - cx - ex * s, y - fy + 3 * s) - 4.4 * s, 0.8), TUR,
                       0.95, box=(cx - 14 * s, fy - 12 * s, cx + 14 * s, fy + 6 * s))
                c.tint(lambda x, y, ex=ex, fy=fy: cover(math.hypot(x - cx - ex * s, y - fy + 3 * s) - 1.8 * s, 0.7),
                       (0.06, 0.04, 0.03), 0.95, box=(cx - 14 * s, fy - 12 * s, cx + 14 * s, fy + 6 * s))
            sd_beak = lambda x, y, fy=fy: sd_poly(x, y, [(cx - 3.4 * s, fy - 4 * s), (cx + 3.4 * s, fy - 4 * s),
                                                          (cx, fy + 14 * s)])
            c.tint(lambda x, y, sd_beak=sd_beak: cover(sd_beak(x, y), 0.8), CREAM[2][1], 0.92,
                   box=(cx - 5 * s, fy - 6 * s, cx + 5 * s, fy + 16 * s))
            c.tint(lambda x, y, fy=fy: cover(sd_poly(x, y, [(cx - 1.6 * s, fy + 7 * s), (cx + 1.6 * s, fy + 7 * s),
                                                            (cx, fy + 14.5 * s)]), 0.8), OCH, 0.95,
                   box=(cx - 5 * s, fy + 4 * s, cx + 5 * s, fy + 16 * s))
            # cheek stripes, ochre
            for sg in (-1, 1):
                c.tint(lambda x, y, sg=sg, fy=fy: cover(sd_segment(x, y, cx + sg * 12 * s, fy + 1 * s, cx + sg * 14 * s,
                                                                   fy + 9 * s) - 1.0 * s, 0.7), OCH, 0.9,
                       box=(cx - 16 * s, fy - 2 * s, cx + 16 * s, fy + 12 * s))
    # Thong lashings (y 0 and 128 of each period) with a bead.
    L = Forge()
    for ly in (0.0, 128.0, 256.0):
        thong_wrap(L, cx, hw, ly - 7.0, ly + 7.0, top, 6, slant=2.4, w=1.0 + 0.1 * s)
    L.tile(None, 256)
    c.draw(L, LEATHER, shade=0.5, offset=(0.8, 1.1), blur=0.7, spec=0.35, gloss=18,
           tone=lambda x, y: 0.05 * math.sin(y * 0.7))
    B = Forge()
    for ly, bx in ((0.0, 5.5), (128.0, -5.5), (256.0, 5.5)):
        B.dome(cx + bx * s, ly + 0.0, 2.4 * s, top * 0.75 + 0.5)
    B.tile(None, 256)
    c.draw(B, BONE, shade=0.5, offset=(0.7, 1.0), blur=0.6, spec=0.7, gloss=24)
    return c.img


def frame_art(right):
    # The pole's centre 30 and half width 15 (x 15 to 45): it straddles the bag's edge (the middle of the file's 64);
    # on the body's side a strip of darker hide with eyelets, a thong passing in and out of them.
    img = pole_art(64, 256, 30.0, 14.0, 30201, flip=right, faces=True)
    w, h = 64, 256

    def mxx(x):
        return w - x if right else x

    # The hide's hem: a strip from the pole to x 56, fading out by 63, stitched, with an eyelet every 32 down.
    hem = Image(w, h)
    for y in range(h):
        for x in range(w):
            X, Y = mxx(x + 0.5), y + 0.5
            if X < 40.0:
                continue
            a = 1.0 - smoothstep(53.0, 62.0, X)
            ey = (Y - 16.0) % 32.0 - 16.0
            col = ramp(HIDE, 0.5 + 0.12 * (1 - smoothstep(41, 60, X)) - 0.05 * smoothstep(48, 60, X))
            hem.over(y * w + x, col, a * smoothstep(40.0, 44.0, X))
            # stitch line
            if abs(X - 50.0) < 0.6 and (int(Y) % 5) < 3:
                hem.over(y * w + x, (0.16, 0.09, 0.05), 0.8 * a)
            # eyelet
            d = math.hypot(X - 47.0, ey)
            hem.over(y * w + x, (0.03, 0.018, 0.01), cover(d - 2.0, 0.8) * a)
            if d < 3.4 and d > 1.6:
                hem.over(y * w + x, (0.3, 0.17, 0.08), 0.85 * cover(abs(d - 2.5) - 0.7, 0.7) * a)
    # under the pole: composite the pole over the hem
    out = Image(w, h)
    for i in range(w * h):
        if hem.a[i] > 0:
            out.over(i, (hem.r[i], hem.g[i], hem.b[i]), hem.a[i])
    for i in range(w * h):
        if img.a[i] > 0:
            out.over(i, (img.r[i], img.g[i], img.b[i]), img.a[i])
    # Thong from the lashing out through the eyelets (a slanting run over the hem)
    c = Ctx(w, h, right)
    t = Forge()
    for k in range(-1, 9):
        y0 = 16.0 + 32.0 * k
        t.bar([(40.0, y0 - 14.0), (44.0, y0 - 9.0), (47.0, y0), (44.0, y0 + 9.0), (40.0, y0 + 14.0)], 0.9, 0.9, 0.6)
    t.tile(None, 256)
    c.img = out
    c.draw(t, LEATHER, shade=0.4, offset=(0.7, 1.0), blur=0.6, spec=0.35, gloss=18)
    # a soft shade the pole casts on the hem is in its own shadow
    return c.img


def frame():
    frame_art(False).save("frame.png")
    return frame_art(True).save("frame_outer.png")


# --- Top and base ---------------------------------------------------------------------------------------------------
# The top, 256 x 64, tiled across: a carved lintel pole lying along the bag's top (y 32 to 58, a round log, grain along
# it), a row of stepped triangles painted on it every 32 (ochre pointing up, turquoise pointing down, cream dots),
# lashed with thong and a bead at x 0 and 128, and two small feathers tied to it lying along its top (x 44 to 92 and 164
# to 214), their tips just rising. Clear above and below.

def feather_pts(x0, y0, x1, y1, w, n=14):
    """A feather's outline: a lens from (x0, y0) to (x1, y1), w its half width at the widest."""
    dx, dy = x1 - x0, y1 - y0
    ln = math.hypot(dx, dy)
    ux, uy = dx / ln, dy / ln
    px, py = -uy, ux
    up, dn = [], []
    for i in range(n + 1):
        t = i / n
        wd = w * math.sin(math.pi * t) ** 0.8 * (1 - 0.35 * t)
        up.append((x0 + dx * t + px * wd, y0 + dy * t + py * wd))
        dn.append((x0 + dx * t - px * wd, y0 + dy * t - py * wd))
    return up + dn[::-1]


def top():
    w, h = 256, 64
    c = Ctx(w, h)
    cy, hh = 45.0, 13.0
    tone, bump0 = wood_tone(30301, w, h, 16.0, 3.0)
    f = Forge()
    f.shape(lambda x, y: sd_box(x, y, 128.0, cy, 400.0, hh, 0.0), (-80, cy - hh, 336, cy + hh), bevel=hh,
            top=hh * 0.6, bump=lambda x, y: 0.5 * Noise(30302, 16, 21).fbm(x / 16, y / 3, 3))
    f.tile(256)
    c.draw(f, WOOD, tone=tone, shade=0.55, offset=(1.2, 1.8), blur=1.1, spec=0.3, gloss=18, gain=1.15)
    # Painted stepped triangles: ochre up, turquoise down, cream dots between.
    for k in range(-1, 9):
        x0 = 32.0 * k
        up = poly([(x0 + 3, cy + 6), (x0 + 19, cy + 6), (x0 + 11, cy - 7)])[0]
        dn = poly([(x0 + 19, cy - 6), (x0 + 35, cy - 6), (x0 + 27, cy + 6)])[0]
        c.tint(lambda x, y, up=up: cover(up(x, y), 0.8), OCH, 0.95, box=(x0, cy - 9, x0 + 24, cy + 9))
        c.tint(lambda x, y, dn=dn: cover(dn(x, y), 0.8), TUR, 0.95, box=(x0 + 14, cy - 9, x0 + 40, cy + 9))
        c.tint(lambda x, y, x0=x0: cover(math.hypot(x - (x0 + 19), y - (cy + 1)) - 1.2, 0.8), CREAM[2][1], 0.9,
               box=(x0 + 15, cy - 3, x0 + 23, cy + 5))
    for yy in (cy - 11.0, cy + 11.5):
        c.tint(lambda x, y, yy=yy: cover(abs(y - yy) - 0.8, 0.7), (0.09, 0.05, 0.03), 0.8, box=(0, yy - 3, w, yy + 3))
    # Lashings and beads.
    L = Forge()
    for lx in (0.0, 128.0, 256.0):
        thong_wrap_h(L, cy, hh, lx - 7.0, lx + 7.0, hh * 0.6, 6, slant=2.2, w=1.05)
    L.tile(256)
    c.draw(L, LEATHER, shade=0.5, offset=(0.8, 1.1), blur=0.7, spec=0.35, gloss=18)
    B = Forge()
    for bx, bz in ((0.0, 1.0), (128.0, 1.0), (256.0, 1.0)):
        B.dome(bx, cy - 6.0, 2.6, hh * 0.45)
    B.tile(256)
    c.draw(B, TURQ, shade=0.5, offset=(0.7, 1.0), blur=0.6, spec=0.7, gloss=24)
    # Two small feathers tied on and lying along the top: they rise a little toward their tips.
    for fx, tilt, hue in ((50.0, -5.0, 0), (170.0, -3.0, 1)):
        pts = feather_pts(fx, cy - 9.0, fx + 44.0, cy - 13.0 + tilt * 0.6, 3.4)
        sd, box = poly(pts)
        ff = Forge()
        ff.shape(sd, box, bevel=1.4, top=0.9, ridge=0.1,
                 bump=lambda x, y: 0.0)
        ff.build(w, h)
        ff.draw(c.img, CREAM if hue == 0 else OCHRE, shade=0.5, offset=(0.8, 1.2), blur=0.7, spec=0.2, gloss=14)
        # the quill and a band
        c.tint(lambda x, y, fx=fx, tilt=tilt: cover(sd_segment(x, y, fx + 2, cy - 9.0, fx + 43.0, cy - 13.0 + tilt * 0.6)
                                                    - 0.45, 0.6), (0.3, 0.2, 0.1), 0.8, box=(fx, cy - 18, fx + 46, cy - 6))
        c.tint(lambda x, y, fx=fx: cover(sd_segment(x, y, fx + 11, cy - 17.0, fx + 11, cy - 4.0) - 1.4, 0.6) *
               (1.0 if hue == 0 else 0.0), TUR, 0.85, box=(fx + 6, cy - 18, fx + 16, cy - 4))
    return c.img.save("top.png")


def base():
    w, h = 256, 32
    c = Ctx(w, h)
    cy, hh = 16.0, 8.0
    tone, bump0 = wood_tone(30401, w, h, 16.0, 3.0)
    f = Forge()
    f.shape(lambda x, y: sd_box(x, y, 128.0, cy, 400.0, hh, 0.0), (-80, cy - hh, 336, cy + hh), bevel=hh, top=hh * 0.6,
            bump=lambda x, y: 0.5 * Noise(30402, 16, 10).fbm(x / 16, y / 3, 3))
    f.tile(256)
    c.draw(f, WOOD, tone=tone, shade=0.55, offset=(1.0, 1.5), blur=0.9, spec=0.3, gloss=18, gain=1.15)
    for k in range(-1, 9):
        x0 = 32.0 * k
        c.tint(lambda x, y, x0=x0: cover(sd_box(x, y, x0 + 16.0, cy, 9.0, 1.6, 0.0), 0.8) *
               (1.0 if int(k) % 2 == 0 else 0.0), OCH, 0.9, box=(x0, cy - 3, x0 + 32, cy + 3))
        c.tint(lambda x, y, x0=x0: cover(sd_box(x, y, x0 + 16.0, cy, 9.0, 1.6, 0.0), 0.8) *
               (1.0 if int(k) % 2 == 1 else 0.0), TUR, 0.9, box=(x0, cy - 3, x0 + 32, cy + 3))
    L = Forge()
    for lx in (0.0, 128.0, 256.0):
        thong_wrap_h(L, cy, hh, lx - 6.0, lx + 6.0, hh * 0.6, 5, slant=1.8, w=0.95)
    L.tile(256)
    c.draw(L, LEATHER, shade=0.5, offset=(0.7, 1.0), blur=0.6, spec=0.35, gloss=18)
    return c.img.save("base.png")


# --- Corners --------------------------------------------------------------------------------------------------------
# Corners, 64 x 64: a solid joint where two poles cross (the file's 10 to 54 square is fully opaque): a block of dark wood
# under two crossed poles, their ends cut and painted, bound with thong where they cross, a bead at the knot. Drawn once
# lit from the top left and mirrored for each corner (the shapes mirrored, the light not), each with its own grain and
# bead.

CORNER_LO, CORNER_HI = 10.0, 54.0


def corners():
    s, cc, hw = 64, 32.0, (CORNER_HI - CORNER_LO) / 2
    for name, sx, sy in (("corner_tl.png", -1, -1), ("corner_tr.png", 1, -1), ("corner_bl.png", -1, 1),
                         ("corner_br.png", 1, 1)):
        seed = 30501 + sx + 3 * sy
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
        blk.draw(img, WOODD, shade=0.6, offset=(1.2, 1.7), blur=1.0, spec=0.2, gloss=16, gain=1.1, tone=tone, mapping=mp)
        # The crossed poles (horizontal and vertical logs), their outer ends reaching to 5 on the corner's outside.
        pl = Forge()
        pl.shape(lambda x, y: sd_box(x, y, 31.0, 22.0, 26.0, 5.6, 1.2), (5, 16, 57, 28), bevel=5.0, top=3.4, bump=bump)
        pl.shape(lambda x, y: sd_box(x, y, 22.0, 31.0, 5.6, 26.0, 1.2), (16, 5, 28, 57), bevel=5.0, top=3.4, z=0.5,
                 bump=bump)
        pl.build(s, s)
        pl.draw(img, WOOD, shade=0.55, offset=(1.0, 1.5), blur=0.9, spec=0.3, gloss=18, gain=1.15, tone=tone, mapping=mp)
        # Painted bands near each log end and a turquoise end cap.
        for (x0, x1, y0, y1) in ((6, 10, 16.4, 27.6), (16.4, 27.6, 6, 10)):
            tint_in(img, ins(lambda x, y, b=(x0, x1, y0, y1): cover(sd_box(x, y, (b[0] + b[1]) / 2, (b[2] + b[3]) / 2,
                                                                          (b[1] - b[0]) / 2, (b[3] - b[2]) / 2, 0.3), 0.8)),
                    OCH, 0.9)
        for (x0, x1, y0, y1) in ((12.5, 14.0, 16.4, 27.6), (16.4, 27.6, 12.5, 14.0)):
            tint_in(img, ins(lambda x, y, b=(x0, x1, y0, y1): cover(sd_box(x, y, (b[0] + b[1]) / 2, (b[2] + b[3]) / 2,
                                                                          (b[1] - b[0]) / 2, (b[3] - b[2]) / 2, 0.2), 0.8)),
                    TUR, 0.9)
        # Thong binding where they cross, and a bead.
        lf = Forge()
        for k in range(7):
            t = k / 6.0
            lf.bar([(15.0 + 14.0 * 0.0, 15.5 + 12.0 * t), (28.5, 15.5 + 12.0 * t + 2.0)], 1.0, 1.0, 3.8)
            lf.bar([(15.5 + 12.0 * t, 15.0), (15.5 + 12.0 * t + 2.0, 28.5)], 1.0, 1.0, 4.0)
        lf.build(s, s)
        lf.draw(img, LEATHER, shade=0.5, offset=(0.8, 1.1), blur=0.7, spec=0.35, gloss=18, mapping=mp)
        bd = Forge()
        bd.dome(22.0, 22.0, 3.0, 3.8)
        bd.build(s, s)
        bd.draw(img, BONE if (sx + sy) % 4 == 0 else TURQ, shade=0.5, offset=(0.8, 1.1), blur=0.6, spec=0.7, gloss=24,
                mapping=mp)
        # a short feather end at the far end of the outer pole, lying, small
        img.save(name)


# --- Emblem ---------------------------------------------------------------------------------------------------------
# The crest, 128 x 128: the Earth Mother's two eyes, this theme's own emblem (no copy of any game crest): the sun
# (An'she, gold, rayed) and the moon (Mu'sha, the White Lady, pale blue) side by side in a ring of painted wood set with
# beads, a pair of curving horns carved in bone rising off the ring, two small feathers tied at its foot lying across.
# The ring is centred (64, 72), 92 across; lit from the top left.

CREST_C, CREST_R = (64.0, 72.0), 46.0


def horn_bar(f, pts, w0, w1, z):
    n = len(pts) - 1
    for i in range(n):
        f.bar([pts[i], pts[i + 1]], lerp(w0, w1, i / n), lerp(w0, w1, (i + 1) / n), z)


def crest():
    s = 128
    cx, cy = CREST_C
    R = CREST_R
    img = Image(s, s)
    tone, bump = wood_tone(30601, s, s, 4.0, 4.0)
    # The bone horns first (behind the ring): each a tapering curve, ridged.
    hp = bezier((44.0, 40.0), (14.0, 40.0), (4.0, 14.0), (34.0, 6.0), 26)
    hp2 = [(128.0 - x, y) for x, y in hp]
    horn = Forge()
    for pts in (hp, hp2):
        horn_bar(horn, pts, 6.8, 1.0, 0.4)
    horn.build(s, s)
    horn.draw(img, BONE, shade=0.6, offset=(1.2, 1.7), blur=1.0, spec=0.4, gloss=22, gain=1.2,
              tone=lambda x, y: 0.05 * math.sin((x * 0.9 + y * 1.3)))
    # Growth rings across the horns: thin dark arcs.
    for pts in (hp, hp2):
        for k in range(3, 22, 4):
            px, py = pts[k]
            qx, qy = pts[k + 1]
            tx, ty = qx - px, qy - py
            ln = math.hypot(tx, ty) or 1.0
            nx, ny = -ty / ln, tx / ln
            wd = lerp(6.8, 1.0, k / 26.0)
            tint_in(img, lambda x, y, px=px, py=py, nx=nx, ny=ny, wd=wd: cover(sd_segment(x, y, px - nx * wd, py - ny * wd,
                                                                                             px + nx * wd, py + ny * wd) - 0.6,
                                                                              0.6), (0.22, 0.15, 0.08), 0.65,
                    box=(px - 9, py - 9, px + 9, py + 9), ref=0.5)
    # The ring: a wooden torus, a dark hide disc in it.
    ring = Forge()
    ring.shape(lambda x, y: abs(math.hypot(x - cx, y - cy) - (R - 5.0)) - 5.2, (cx - R - 2, cy - R - 2, cx + R + 2, cy + R + 2),
               bevel=5.2, top=3.6, bump=bump)
    ring.build(s, s)
    ring.draw(img, WOOD, shade=0.65, offset=(1.5, 2.0), blur=1.3, spec=0.3, gloss=18, gain=1.15, tone=tone)
    disc = Forge()
    disc.shape(lambda x, y: math.hypot(x - cx, y - cy) - (R - 9.6), (cx - R, cy - R, cx + R, cy + R), bevel=1.0, top=0.1,
               z=-0.2)
    disc.build(s, s)
    disc.draw(img, HIDE, shade=0.0, spec=0.05, gloss=10, tone=lambda x, y: -0.34 + 0.1 * math.hypot(x - cx, y - cy) / R)
    # Painted ring: ochre and turquoise dashes alternating round it, each across the ring.
    for k in range(24):
        a = TAU * (k + 0.5) / 24
        ca, sa = math.cos(a), math.sin(a)
        px, py = cx + (R - 5.0) * ca, cy + (R - 5.0) * sa
        col = OCH if k % 2 == 0 else TUR
        tint_in(img, lambda x, y, px=px, py=py, ca=ca, sa=sa: cover(max(abs((x - px) * ca + (y - py) * sa) - 3.8,
                                                                        abs(-(x - px) * sa + (y - py) * ca) - 1.5), 0.7),
                col, 0.92, box=(px - 6, py - 6, px + 6, py + 6))
    # Beads between the dashes (bone) at every fourth.
    bd = Forge()
    for k in range(0, 24, 4):
        a = TAU * k / 24
        bd.dome(cx + (R - 5.0) * math.cos(a), cy + (R - 5.0) * math.sin(a), 2.5, 3.6)
    bd.build(s, s)
    bd.draw(img, BONE, shade=0.5, offset=(0.8, 1.2), blur=0.7, spec=0.7, gloss=24)
    # The eyes: the sun, rayed, and the moon, its shadow side crescent.
    sx_, sy_, sr = cx - 18.0, cy + 2.0, 12.5
    mx_, my_, mr = cx + 19.0, cy + 2.0, 12.0
    sun = Forge()
    sun.shape(lambda x, y: math.hypot(x - sx_, y - sy_) - sr, (sx_ - sr, sy_ - sr, sx_ + sr, sy_ + sr), bevel=sr, top=sr * 0.5)
    for k in range(12):
        a = TAU * k / 12 + 0.26
        long_ = 9.5 if k % 2 == 0 else 6.0
        sun.spike((sx_ + (sr + long_) * math.cos(a), sy_ + (sr + long_) * math.sin(a)),
                  (sx_ + (sr - 0.5) * math.cos(a), sy_ + (sr - 0.5) * math.sin(a)), 2.5, z=0.5, ridge=0.5)
    sun.build(s, s)
    sun.draw(img, GOLD, shade=0.6, offset=(1.0, 1.4), blur=0.9, spec=0.6, gloss=22, gain=1.1)
    moon = Forge()
    moon.shape(lambda x, y: math.hypot(x - mx_, y - my_) - mr, (mx_ - mr, my_ - mr, mx_ + mr, my_ + mr), bevel=mr, top=mr * 0.5)
    moon.build(s, s)
    MOON = [(0.0, (0.12, 0.16, 0.26)), (0.3, (0.34, 0.42, 0.58)), (0.55, (0.64, 0.74, 0.9)), (0.8, (0.84, 0.91, 1.0)),
            (1.0, (1.0, 1.0, 1.0))]
    nm = Noise(30602, 16, 16)
    moon.draw(img, MOON, shade=0.6, offset=(1.0, 1.4), blur=0.9, spec=0.4, gloss=20, gain=1.1,
              tone=lambda x, y: 0.1 * nm.fbm(x / 3, y / 3, 3))
    # Craters on the moon, a shadow bite on its lower right; a gleam on the sun.
    for (dx, dy, rr) in ((-4.0, -3.0, 2.6), (3.0, 4.0, 2.0), (4.5, -4.5, 1.5), (-5.0, 4.0, 1.3)):
        tint_in(img, lambda x, y, dx=dx, dy=dy, rr=rr: cover(math.hypot(x - mx_ - dx, y - my_ - dy) - rr, 0.8),
                (0.42, 0.5, 0.68), 0.6, box=(mx_ - 12, my_ - 12, mx_ + 12, my_ + 12), ref=0.7)
    shade_in(img, lambda x, y: cover(math.hypot(x - mx_, y - my_) - mr, 1.0) *
             (1 - cover(math.hypot(x - mx_ + 6.0, y - my_ + 5.0) - 12.5, 1.5)) * 0.55, 0.8)
    glow_at(img, sx_, sy_, 9.0, 0.16, (1.0, 0.9, 0.55), cut=22)
    # A painted step band under the eyes and a small ochre diamond between them.
    for k in range(-3, 4):
        px = cx + k * 8.0
        tint_in(img, lambda x, y, px=px: cover(sd_poly(x, y, [(px - 4.0, cy + 26.0), (px + 4.0, cy + 26.0), (px, cy + 20.0)]), 0.7),
                OCH if k % 2 == 0 else TUR, 0.85, box=(px - 6, cy + 18, px + 6, cy + 28), ref=0.12)
    tint_in(img, lambda x, y: cover(sd_poly(x, y, [(cx, cy - 6.0), (cx + 3.5, cy + 2.0), (cx, cy + 10.0), (cx - 3.5, cy + 2.0)]), 0.7),
            CREAM[2][1], 0.8, box=(cx - 6, cy - 8, cx + 6, cy + 12), ref=0.12)
    # Two small feathers tied at the foot, lying across it (their quills to the middle, a thong wrap and bead).
    for sg, col, band in ((-1, CREAM, TUR), (1, OCHRE, CREAM[2][1])):
        pts = feather_pts(cx + sg * 3.0, 119.0 + sg * 0.5, cx + sg * 39.0, 114.5 - sg * 1.0, 3.3)
        sd, box = poly(pts)
        ff = Forge()
        ff.shape(sd, box, bevel=1.5, top=1.0, ridge=0.1)
        ff.build(s, s)
        ff.draw(img, col, shade=0.55, offset=(0.9, 1.3), blur=0.8, spec=0.2, gloss=14)
        tint_in(img, lambda x, y, sg=sg: cover(sd_segment(x, y, cx + sg * 3.0, 119.0 + sg * 0.5, cx + sg * 38.0,
                                                          114.5 - sg * 1.0) - 0.45, 0.6), (0.3, 0.2, 0.1), 0.75,
                box=(cx - 42, 108, cx + 42, 124))
        tint_in(img, lambda x, y, sg=sg, band=band: cover(abs(x - (cx + sg * 30.0)) - 1.5, 0.6) * cover(abs(y - 115.5) - 3.6, 0.8),
                band, 0.85, box=(cx - 42, 108, cx + 42, 124))
    knot = Forge()
    for k in range(4):
        knot.bar([(cx - 5.0, 115.0 + k * 1.6 - 2.4), (cx + 5.0, 116.0 + k * 1.6 - 2.4)], 0.85, 0.85, 1.6)
    knot.dome(cx, 118.0, 2.6, 2.0)
    knot.build(s, s)
    knot.draw(img, LEATHER, shade=0.5, offset=(0.7, 1.0), blur=0.6, spec=0.4, gloss=18)
    return img.save("crest.png")


def glow():
    s = 128
    img = white(s, s)
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - 64, y + 0.5 - 64)
            img.a[y * s + x] = math.exp(-(d / 26.0) ** 2) * (1 - smoothstep(52.0, 62.0, d))
    return img.save("glow.png")


# --- Windmill and its blades ----------------------------------------------------------------------------------------
# The windmill, 128 x 128: a Thunder Bluff windmill's tower (the wiki: "framed by big tauren totems and windmills"; its
# shape is this theme's own): a tapering timber tower from its foot (y 126, 46 across) to its head (y 70, 22 across), planks
# painted dark between, three thong lashings, a small door; on its head a little house under a hide roof with an ochre
# stripe, its hub at the middle of the file (64, 64) where blades.png turns. blades.png, 128 x 128: four blades turning
# about the file's middle, each a spar with a tapering sail of pale hide stitched in bays, an ochre band at its outer end.

def windmill():
    s = 128
    img = Image(s, s)
    tone, bump = wood_tone(30701, s, s, 4.0, 6.0)
    tw = [(41.0, 126.0), (87.0, 126.0), (75.0, 72.0), (53.0, 72.0)]
    sd, box = convex_sdf(tw)
    t = Forge()
    t.shape(sd, box, bevel=3.0, top=2.0, bump=bump)
    t.build(s, s)
    t.draw(img, WOOD, shade=0.6, offset=(1.4, 1.9), blur=1.2, spec=0.25, gloss=16, gain=1.1, tone=tone)
    # Planks: dark seams between boards, following the taper.
    for k in range(1, 6):
        t_ = k / 6.0
        tint_in(img, lambda x, y, t_=t_: cover(abs(x - (lerp(53.0, 41.0, (y - 72.0) / 54.0) + (lerp(75.0, 87.0, (y - 72.0) / 54.0) - lerp(53.0, 41.0, (y - 72.0) / 54.0)) * t_)) - 0.55, 0.6) if 72.0 <= y <= 126.0 else 0.0,
                (0.07, 0.04, 0.02), 0.7, box=(38, 70, 90, 128), ref=0.5)
    # Cross braces (an X) lashed.
    br = Forge()
    br.bar([(48.0, 120.0), (80.0, 80.0)], 1.7, 1.7, 2.0)
    br.bar([(80.0, 120.0), (48.0, 80.0)], 1.7, 1.7, 2.2)
    br.build(s, s)
    br.draw(img, WOODD, shade=0.55, offset=(0.9, 1.3), blur=0.8, spec=0.25, gloss=16, tone=lambda x, y: 0.1)
    lf = Forge()
    for ly in (82.0, 104.0, 122.0):
        wd = lerp(11.0, 23.0, (ly - 72.0) / 54.0)
        for k in range(3):
            lf.bar([(64.0 - wd, ly - 1.8 + k * 1.8), (64.0 + wd, ly - 0.6 + k * 1.8)], 0.9, 0.9, 2.3)
    lf.build(s, s)
    lf.draw(img, LEATHER, shade=0.5, offset=(0.8, 1.1), blur=0.7, spec=0.35, gloss=18)
    # A small arched door.
    tint_in(img, lambda x, y: cover(sd_box(x, y, 64.0, 119.0, 4.5, 6.5, 2.0), 0.8), (0.04, 0.025, 0.015), 0.9,
            box=(58, 110, 70, 127), ref=0.3)
    # The head: a little house and its hide roof.
    hs = Forge()
    hs.shape(lambda x, y: sd_box(x, y, 64.0, 66.0, 11.0, 8.0, 1.5), (52, 56, 76, 76), bevel=2.0, top=1.6, bump=bump)
    hs.build(s, s)
    hs.draw(img, WOODD, shade=0.6, offset=(1.2, 1.7), blur=1.0, spec=0.25, gloss=16, gain=1.1, tone=tone)
    roof = [(46.0, 60.0), (82.0, 60.0), (64.0, 40.0)]
    rsd, rbox = convex_sdf(roof)
    rf = Forge()
    rf.shape(rsd, rbox, bevel=1.2, top=0.8, ridge=0.3)
    rf.build(s, s)
    rf.draw(img, HIDE, shade=0.6, offset=(1.2, 1.7), blur=1.0, spec=0.2, gloss=14, gain=1.1, tone=lambda x, y: 0.1)
    for k, col in enumerate((OCH, TUR)):
        tint_in(img, lambda x, y, k=k: cover(sd_segment(x, y, 64.0 - 14.5 + k * 3.0, 58.5 - 2.0 * k, 64.0 + 14.5 - k * 3.0,
                                                        58.5 - 2.0 * k) - 1.0, 0.7), col, 0.85, box=(46, 50, 82, 62), ref=0.3)
    # the roof's ridge pole sticking out and a bead.
    rd = Forge()
    rd.bar([(64.0, 40.0), (64.0, 33.0)], 1.0, 1.0, 1.0)
    rd.dome(64.0, 32.0, 2.4, 1.2)
    rd.build(s, s)
    rd.draw(img, BONE, shade=0.5, offset=(0.8, 1.1), blur=0.6, spec=0.7, gloss=24)
    return img.save("windmill.png")


def blades():
    s = 128
    c = 64.0
    img = Image(s, s)
    SAIL = [(0.0, (0.3, 0.22, 0.14)), (0.3, (0.52, 0.4, 0.26)), (0.55, (0.72, 0.6, 0.42)), (0.8, (0.86, 0.76, 0.58)),
            (1.0, (0.97, 0.9, 0.74))]
    tone, bump = wood_tone(30801, s, s, 4.0, 4.0)
    for k in range(4):
        a = math.radians(-20.0 + 90.0 * k)
        ux, uy = math.cos(a), math.sin(a)
        nx, ny = -uy, ux
        # The sail lies on the trailing side of the spar from r 14 to 58, widening outward.
        pts = [(c + ux * 14.0 + nx * 1.5, c + uy * 14.0 + ny * 1.5), (c + ux * 58.0 + nx * 1.5, c + uy * 58.0 + ny * 1.5),
               (c + ux * 58.0 + nx * 15.0, c + uy * 58.0 + ny * 15.0), (c + ux * 14.0 + nx * 6.5, c + uy * 14.0 + ny * 6.5)]
        sd, box = poly(pts)
        f = Forge()
        f.shape(sd, box, bevel=1.4, top=0.9, ridge=0.2, bump=lambda x, y: 0.2 * bump(x, y))
        f.build(s, s)
        f.draw(img, SAIL, shade=0.55, offset=(1.0, 1.5), blur=1.0, spec=0.1, gloss=12, gain=1.1)
        # stitched bays across, an ochre band at the outer end, a turquoise line inside it
        for r in (26.0, 38.0, 50.0):
            wd = lerp(6.5, 15.0, (r - 14.0) / 44.0)
            tint_in(img, lambda x, y, r=r, wd=wd: cover(sd_segment(x, y, c + ux * r + nx * 1.5, c + uy * r + ny * 1.5,
                                                                   c + ux * r + nx * wd, c + uy * r + ny * wd) - 0.5, 0.6)
                    * (1.0 if int((x + y) * 1.0) % 3 else 0.5), (0.3, 0.2, 0.1), 0.7, box=(c - 64, c - 64, c + 64, c + 64), ref=0.7)
        tint_in(img, lambda x, y: cover(sd_poly(x, y, [(c + ux * 51.0 + nx * 1.5, c + uy * 51.0 + ny * 1.5),
                                                       (c + ux * 58.0 + nx * 1.5, c + uy * 58.0 + ny * 1.5),
                                                       (c + ux * 58.0 + nx * 15.0, c + uy * 58.0 + ny * 15.0),
                                                       (c + ux * 51.0 + nx * 13.5, c + uy * 51.0 + ny * 13.5)]), 0.8), OCH, 0.9,
                box=(0, 0, s, s), ref=0.7)
        tint_in(img, lambda x, y: cover(sd_segment(x, y, c + ux * 49.0 + nx * 1.5, c + uy * 49.0 + ny * 1.5,
                                                   c + ux * 49.0 + nx * 13.2, c + uy * 49.0 + ny * 13.2) - 0.9, 0.7), TUR, 0.9,
                box=(0, 0, s, s), ref=0.7)
        sp = Forge()
        sp.bar([(c + ux * 8.0, c + uy * 8.0), (c + ux * 60.0, c + uy * 60.0)], 1.7, 1.2, 1.6)
        sp.bar([(c + ux * 14.0 + nx * 1.0, c + uy * 14.0 + ny * 1.0), (c + ux * 14.0 + nx * 8.0, c + uy * 14.0 + ny * 8.0)],
               0.9, 0.9, 1.4)
        sp.bar([(c + ux * 58.0 + nx * 1.0, c + uy * 58.0 + ny * 1.0), (c + ux * 58.0 + nx * 16.0, c + uy * 58.0 + ny * 16.0)],
               0.9, 0.9, 1.4)
        sp.build(s, s)
        sp.draw(img, WOOD, shade=0.5, offset=(0.9, 1.3), blur=0.8, spec=0.3, gloss=18, tone=tone)
    hub = Forge()
    hub.shape(lambda x, y: math.hypot(x - c, y - c) - 7.5, (c - 8, c - 8, c + 8, c + 8), bevel=3.0, top=2.6, z=0.8)
    hub.dome(c, c, 2.6, 3.4)
    hub.build(s, s)
    hub.draw(img, WOODD, shade=0.5, offset=(1.0, 1.4), blur=0.8, spec=0.3, gloss=18, gain=1.1, tone=lambda x, y: 0.12)
    tint_in(img, lambda x, y: cover(math.hypot(x - c, y - c) - 2.6, 0.7), TUR, 0.95, box=(c - 4, c - 4, c + 4, c + 4), ref=0.3)
    return img.save("blades.png")


# --- Kodo skull -----------------------------------------------------------------------------------------------------
# A horned kodo's skull, 128 x 128, bone, side on and facing left: a long heavy skull, its nose horn, two curving horns
# off the brow, an eye socket and a nostril, a row of teeth, a crack, red-ochre stripes painted across the brow and a
# turquoise bead tied to the horn. It leans, so it rests on its horn tips and snout. Lit from the top left.

def skull():
    s = 128
    img = Image(s, s)
    bn = Noise(30901, 32, 32)
    bump = lambda x, y: 0.3 * bn.fbm(x / 4, y / 4, 3)
    head = lambda x, y: min(sd_ellipse(x, y, 82.0, 72.0, 24.0, 22.0),
                            sd_poly(x, y, [(76.0, 52.0), (50.0, 62.0), (22.0, 80.0), (20.0, 90.0), (30.0, 98.0), (60.0, 96.0),
                                           (80.0, 92.0)]),
                            sd_capsule(x, y, 26.0, 88.0, 40.0, 90.0, 6.5, 7.0))
    f = Forge()
    f.shape(head, (18, 44, 110, 98), bevel=4.5, top=3.2, bump=bump)
    # the nose horn
    nh = bezier((30.0, 78.0), (18.0, 74.0), (10.0, 66.0), (7.0, 52.0), 14)
    horn_bar(f, nh, 5.2, 0.8, 2.4)
    # two horns: the near one curving up and forward over the brow, the far one behind it
    h1 = bezier((88.0, 56.0), (104.0, 24.0), (70.0, 4.0), (44.0, 16.0), 26)
    h2 = bezier((98.0, 62.0), (122.0, 40.0), (112.0, 14.0), (92.0, 10.0), 22)
    horn_bar(f, h2, 5.6, 0.9, 1.6)
    horn_bar(f, h1, 7.2, 1.0, 2.8)
    f.build(s, s)
    f.draw(img, BONE, shade=0.6, offset=(1.3, 1.8), blur=1.1, spec=0.35, gloss=20, gain=1.2,
           tone=lambda x, y: 0.1 * bn.fbm(x / 6 + 3, y / 6, 3) - 0.04)
    # growth rings on the near horn
    for k in range(3, 24, 3):
        px, py = h1[k]
        qx, qy = h1[k + 1]
        tx, ty = qx - px, qy - py
        ln = math.hypot(tx, ty) or 1.0
        nx, ny = -ty / ln, tx / ln
        wd = lerp(7.2, 1.0, k / 26.0)
        tint_in(img, lambda x, y, px=px, py=py, nx=nx, ny=ny, wd=wd: cover(sd_segment(x, y, px - nx * wd, py - ny * wd,
                                                                                         px + nx * wd, py + ny * wd) - 0.5, 0.6),
                (0.3, 0.2, 0.1), 0.6, box=(px - 10, py - 10, px + 10, py + 10), ref=0.55)
    # eye socket, nostril, the cheek's hollow, teeth, a crack.
    shade_in(img, lambda x, y: cover(sd_ellipse(x, y, 66.0, 70.0, 7.0, 6.0), 1.0), 0.88)
    shade_in(img, lambda x, y: cover(sd_ellipse(x, y, 28.0, 84.0, 3.0, 2.2), 0.9), 0.85)
    shade_in(img, lambda x, y: cover(sd_ellipse(x, y, 54.0, 84.0, 12.0, 4.0), 1.5), 0.28)
    for k in range(8):
        px = 31.0 + k * 4.6
        shade_in(img, lambda x, y, px=px: cover(abs(x - px) - 0.35, 0.5) * cover(abs(y - 95.5) - 3.0, 0.5), 0.6)
    crack = [(70.0, 56.0), (73.0, 62.0), (70.0, 68.0)]
    tint_in(img, lambda x, y: max(cover(sd_segment(x, y, *crack[i], *crack[i + 1]) - 0.45, 0.5) for i in range(2)),
            (0.2, 0.14, 0.08), 0.8, ref=0.55)
    # red-ochre stripes across the brow, a turquoise bead tied round the near horn.
    for k in range(3):
        px = 78.0 + k * 6.0
        tint_in(img, lambda x, y, px=px: cover(sd_segment(x, y, px, 50.0 + k * 0, px - 4.0, 62.0) - 1.4, 0.7), OCH, 0.85,
                box=(px - 8, 46, px + 6, 66), ref=0.6)
    bd = Forge()
    bd.dome(h1[8][0] + 1.0, h1[8][1], 2.8, 5.0)
    bd.build(s, s)
    bd.draw(img, TURQ, shade=0.5, offset=(0.8, 1.2), blur=0.7, spec=0.7, gloss=24)
    return img.save("skull.png")


# --- Seed and small lights -------------------------------------------------------------------------------------------

def seed():
    s = 32
    img = Image(s, s)
    f = Forge()
    stalk = bezier((9.0, 29.0), (11.0, 20.0), (16.0, 12.0), (22.0, 4.0), 14)
    f.bar(stalk, 0.7, 0.5, 0.3)
    grains = []
    for k in range(5):
        px, py = stalk[4 + k * 2]
        side = -1 if k % 2 == 0 else 1
        gx, gy = px + side * 2.4, py + 0.4
        grains.append((gx, gy, side))
        f.shape(lambda x, y, gx=gx, gy=gy, side=side: sd_ellipse(x, y, gx, gy, 1.5, 3.0), (gx - 3, gy - 4, gx + 3, gy + 4),
                bevel=1.0, top=1.0, z=0.3)
        ax, ay = gx + side * 4.5, gy - 6.5
        f.bar([(gx, gy - 2.4), (ax, ay)], 0.32, 0.2, 0.6)
    f.build(s, s)
    f.draw(img, GOLD, shade=0.4, offset=(0.6, 0.8), blur=0.5, spec=0.4, gloss=20, tone=lambda x, y: 0.0)
    return img.save("seed.png")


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

def plate(material, outer, w=128, h=32, bevel=2.2, tone=None, rim=None, rim_w=1.6, dark_bevel=0.35, spec=0.3):
    """A plate: outer(x, y) its signed distance, bevelled to a face lit from the top left; tone(x, y) on its ramp; rim: a
    band rim_w wide inside its edge."""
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


# The tab: a slab of painted hide, its left end a wooden cap lashed on (a rounded end), its right end square.
TAB_PTS = (bezier((1.0, 16.0), (3.5, 8.0), (9.0, 2.5), (17.0, 1.0), 12) + [(127.0, 1.0), (127.0, 31.0), (17.0, 31.0)]
           + bezier((17.0, 31.0), (9.0, 29.5), (3.5, 24.0), (1.0, 16.0), 12)[1:-1])
TAB_OUTER = poly(TAB_PTS)[0]


def tabs():
    gr = Noise(31701, 32, 8)
    for name, sel in (("tab.png", False), ("tab_selected.png", True)):
        def tone(x, y, sel=sel):
            return (0.04 if sel else -0.1) + 0.06 * gr.fbm(x / 8, y / 8, 2) - 0.06 * (y - 16) / 16

        img = plate(HIDE, TAB_OUTER, tone=tone, rim=LEATHER, rim_w=1.3, bevel=2.2)
        # the wooden end cap
        cap = Forge()
        cap.shape(lambda x, y: max(TAB_OUTER(x, y), x - 14.0), (0, 0, 15, 32), bevel=2.0, top=1.6,
                  bump=lambda x, y: 0.3 * gr.fbm(x / 2, y / 6, 2))
        cap.build(128, 32)
        cap.draw(img, WOOD, shade=0.3, offset=(0.8, 0.8), blur=0.7, spec=0.3, gloss=18, gain=1.1)
        lf = Forge()
        for k in range(3):
            lf.bar([(13.0 + k * 1.8 - 1.8, 2.0), (14.5 + k * 1.8 - 1.8, 30.0)], 0.8, 0.8, 1.6)
        lf.build(128, 32)
        lf.draw(img, LEATHER, shade=0.4, offset=(0.6, 0.8), blur=0.5, spec=0.35, gloss=18)
        # painted stitches along the lower edge, a band for the chosen one
        if sel:
            tint_in(img, lambda x, y: cover(abs(y - 25.5) - 1.8, 0.7) * (1 - smoothstep(118.0, 126.0, x)) * smoothstep(17.0, 20.0, x), TUR,
                    0.92, ref=0.3)
            tint_in(img, lambda x, y: cover(abs(y - 22.0) - 0.7, 0.6) * smoothstep(17.0, 20.0, x), OCH, 0.9, ref=0.3)
            bd = Forge()
            bd.dome(7.0, 16.0, 2.8, 2.2)
            bd.build(128, 32)
            bd.draw(img, TURQ, shade=0.5, offset=(0.6, 0.9), blur=0.5, spec=0.7, gloss=24)
        else:
            for k in range(0, 14):
                px = 22.0 + k * 7.5
                tint_in(img, lambda x, y, px=px: cover(abs(x - px) - 1.4, 0.6) * cover(abs(y - 25.5) - 0.7, 0.6), (0.18, 0.1, 0.05),
                        0.7, box=(px - 3, 22, px + 3, 29), ref=0.3)
        img.save(name)


BUTTON_OUTER = convex_sdf([(0.5, 8.0), (8.0, 0.5), (120.0, 0.5), (127.5, 8.0), (127.5, 24.0), (120.0, 31.5),
                           (8.0, 31.5), (0.5, 24.0)])[0]


def buttons():
    def rows(y):
        return -0.1 * (y - 16) / 16 + 0.05 * smoothstep(13.0, 12.0, y)

    gr = Noise(31801, 16, 4)
    for name, material, lift, rim, rim_w, band in (("button.png", WOOD, 0.0, LEATHER, 2.0, True),
                                                   ("button_plain.png", HIDE, 0.0, LEATHER, 1.4, False),
                                                   ("button_danger.png", OCHRE, -0.22, WOODD, 1.8, True)):
        img = plate(material, BUTTON_OUTER, tone=lambda x, y, lift=lift: rows(y) + lift + 0.03 * gr.fbm(0.5, y / 3, 2), rim=rim,
                    rim_w=rim_w, dark_bevel=0.4)
        if band:
            c1, c2 = (CREAM[2][1], OCH) if name == "button.png" else (CREAM[2][1], SUN)
            tint_in(img, lambda x, y: cover(abs(y - 16.0) - 1.1, 0.6), c2, 0.85, ref=0.3)
            tint_in(img, lambda x, y: cover(abs(y - 13.0) - 0.5, 0.6) + cover(abs(y - 19.0) - 0.5, 0.6), c1, 0.75, ref=0.3)
        g = Forge()
        for cx in (6.2, 121.8):
            g.dome(cx, 16.0, 2.4, 1.0)
        g.build(128, 32)
        g.draw(img, BONE if band else LEATHER, shade=0.45, offset=(0.4, 0.6), blur=0.5, spec=0.6, gloss=26)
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
    n1, n2 = Noise(31901, 16, 4), Noise(31902, 32, 8)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            depth = 5.0 + 4.0 * n1.fbm(X / 4, 0.5, 2)
            a = clamp(1 - Y / depth) ** 1.4 * (0.8 + 0.2 * n2.fbm(X / 2, Y / 2, 2))
            a += 0.25 * math.exp(-(Y / (depth * 1.4)) ** 2)
            img.a[y * w + x] = clamp(a) * (1 - smoothstep(10.0, 15.5, Y))
    return img.save("edge.png")


# --- Engine art -----------------------------------------------------------------------------------------------------
# The stampede engine's art (themes/next/Stampede.lua): a totem pole that rises and the hide that stretches out from it;
# spirit kodos that trample it into dust. Light (dust, sun, trail, settle, kodo) is white, its shape in the alpha; the rest
# is in its own colours.

# The totem's shaft, 64 x 256, tiled down: the frame's carved pole at a larger size (a log 56 across, x 4 to 60): chevron
# bands, stacked carved faces, thong lashings with beads; its stack repeats every 128.

def totem():
    return pole_art(64, 256, 32.0, 28.0, 32001, faces=True).save("totem.png")


# The cap, 128 x 64: the pole's top, a carved bird facing the viewer, its wings spread wide (five feathers a side in
# ochre, turquoise and cream, fanning from its shoulders), a carved wooden head with a bone beak and ringed eyes and three
# small crest feathers, its neck on the pole's top (x 36 to 92 at the bottom, y 40 to 64).

def totem_cap():
    w, h = 128, 64
    img = Image(w, h)
    tone, bump = wood_tone(32101, w, h, 4.0, 4.0)
    mats = [OCHRE, TURQ, CREAM, OCHRE, TURQ]
    for i in range(4, -1, -1):
        for sg in (-1, 1):
            ang = math.radians(6.0 + 17.0 * i)
            L = 41.0 - 1.5 * i
            x0, y0 = 64.0 + sg * 17.0, 50.0 - 2.0 * i
            x1, y1 = x0 + sg * L * math.cos(ang), y0 - L * math.sin(ang)
            sd, box = poly(feather_pts(x0, y0, x1, y1, 6.4, 16))
            f = Forge()
            f.shape(sd, box, bevel=1.7, top=1.2, ridge=0.1)
            f.build(w, h)
            f.draw(img, mats[i], shade=0.55, offset=(1.0, 1.5), blur=0.9, spec=0.2, gloss=14, gain=1.1)
            tint_in(img, lambda x, y, x0=x0, y0=y0, x1=x1, y1=y1: cover(sd_segment(x, y, x0, y0, x1, y1) - 0.6, 0.6),
                    (0.16, 0.09, 0.05), 0.75, box=(min(x0, x1) - 8, min(y0, y1) - 8, max(x0, x1) + 8, max(y0, y1) + 8), ref=0.45)
            # a cream tip band
            mx_, my_ = lerp(x0, x1, 0.82), lerp(y0, y1, 0.82)
            tint_in(img, lambda x, y, mx_=mx_, my_=my_, x0=x0, y0=y0, x1=x1, y1=y1: cover(
                abs((x - mx_) * (x1 - x0) / L + (y - my_) * (y1 - y0) / L) - 1.2, 0.6) * cover(sd_segment(x, y, x0, y0, x1, y1) - 5.2, 0.8),
                    (0.1, 0.06, 0.03), 0.65, box=(mx_ - 9, my_ - 9, mx_ + 9, my_ + 9), ref=0.45)
    body = Forge()
    body.shape(lambda x, y: sd_box(x, y, 64.0, 54.0, 28.0, 14.0, 6.0), (34, 38, 94, 68), bevel=4.0, top=2.6, bump=bump)
    body.build(w, h)
    body.draw(img, WOOD, shade=0.6, offset=(1.2, 1.8), blur=1.0, spec=0.3, gloss=18, gain=1.15, tone=tone)
    for k in range(-3, 4):
        px = 64.0 + k * 7.5
        tint_in(img, lambda x, y, px=px: cover(sd_poly(x, y, [(px - 3.6, 52.0), (px + 3.6, 52.0), (px, 60.0)]), 0.7),
                OCH if k % 2 == 0 else TUR, 0.9, box=(px - 5, 50, px + 5, 62))
    lf = Forge()
    for k in range(4):
        lf.bar([(37.0, 61.0 + k * 1.3), (91.0, 62.0 + k * 1.3)], 0.85, 0.85, 3.0)
    lf.build(w, h)
    lf.draw(img, LEATHER, shade=0.5, offset=(0.7, 1.0), blur=0.6, spec=0.35, gloss=18)
    head = Forge()
    head.shape(lambda x, y: sd_ellipse(x, y, 64.0, 30.0, 14.0, 15.5), (48, 12, 80, 48), bevel=7.0, top=5.0, bump=bump)
    for k, a in enumerate((-18.0, 0.0, 18.0)):
        ar = math.radians(a)
        head.bar([(64.0 + 6.0 * math.sin(ar), 18.0), (64.0 + 12.0 * math.sin(ar), 3.0 + abs(a) * 0.12)], 2.0, 0.6, 2.0)
    head.build(w, h)
    head.draw(img, WOOD, shade=0.6, offset=(1.2, 1.8), blur=1.0, spec=0.3, gloss=18, gain=1.15, tone=lambda x, y: tone(x, y) + 0.05)
    for ex in (-6.8, 6.8):
        tint_in(img, lambda x, y, ex=ex: cover(math.hypot(x - 64.0 - ex, y - 26.0) - 4.4, 0.8), TUR, 0.95, box=(50, 18, 78, 34))
        tint_in(img, lambda x, y, ex=ex: cover(math.hypot(x - 64.0 - ex, y - 26.0) - 1.8, 0.7), (0.05, 0.03, 0.02), 0.95,
                box=(50, 18, 78, 34))
    br = Forge()
    br.spike((64.0, 52.0), (64.0, 28.0), 4.8, z=3.8, ridge=1.0)
    br.build(w, h)
    br.draw(img, BONE, shade=0.55, offset=(0.9, 1.4), blur=0.8, spec=0.5, gloss=22)
    tint_in(img, lambda x, y: cover(sd_poly(x, y, [(61.5, 42.0), (66.5, 42.0), (64.0, 51.5)]), 0.7), OCH, 0.9, box=(58, 38, 70, 54))
    for sg in (-1, 1):
        tint_in(img, lambda x, y, sg=sg: cover(sd_segment(x, y, 64.0 + sg * 11.0, 28.0, 64.0 + sg * 13.0, 38.0) - 0.9, 0.7),
                OCH, 0.85, box=(46, 24, 82, 42))
    return img.save("totem_cap.png")


def lace():
    w, h = 32, 8
    img = Image(w, h)
    n = Noise(32201, 8, 2)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            d = abs(Y - 4.0)
            a = cover(d - 2.8, 0.9)
            t = 0.55 + 0.25 * (1.0 - (Y - 4.0) / 4.0 * 0.9) * 0.5 - 0.12 * (Y - 4.0) / 4.0
            twist = 0.5 + 0.5 * math.sin((X * 0.9 + Y * 0.7) * 1.2 * math.pi / 2)
            t += 0.12 * (twist - 0.5) + 0.06 * n.fbm(X / 2, Y / 2, 2)
            img.over(y * w + x, ramp(LEATHER, t), a)
    return img.save("lace.png")


def dust():
    s = 64
    img = white(s, s)
    rng = random.Random(32301)
    blobs = [(32 + rng.uniform(-9, 9), 33 + rng.uniform(-6, 6), rng.uniform(8, 12)) for _ in range(6)]
    n = Noise(32302, 16, 16)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            v = sum(math.exp(-(math.hypot(X - bx, Y - by) / r) ** 2) for bx, by, r in blobs) / 2.2
            v *= 0.75 + 0.35 * n.fbm(X / 4, Y / 4, 3)
            d = math.hypot(X - 32, Y - 32)
            img.a[y * s + x] = clamp(v) * 0.9 * (1 - smoothstep(24.0, 30.5, d))
    return img.save("dust.png")


def sun():
    w, h = 64, 128
    img = white(w, h)
    n = Noise(32401, 8, 8)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5 - 32.0, y + 0.5
            core = math.exp(-(X / 9.0) ** 2) * (0.9 + 0.1 * n.fbm(X / 6, Y / 12, 2))
            halo = 0.28 * math.exp(-(X / 20.0) ** 2)
            fade = smoothstep(0.0, 22.0, Y) * (1 - smoothstep(98.0, 128.0, Y))
            side = 1 - smoothstep(26.0, 31.5, abs(X))
            img.a[y * w + x] = clamp(core + halo) * fade * side
    return img.save("sun.png")


def trail():
    w, h = 128, 32
    img = white(w, h)
    n = Noise(32501, 16, 4)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5 - 16.0
            t = X / w
            wd = 3.0 + 8.0 * t
            body = math.exp(-(Y / wd) ** 2) * t ** 1.6 * (0.8 + 0.2 * n.fbm(X / 6, Y / 3, 2))
            head = 0.9 * math.exp(-(((X - 114.0) / 12.0) ** 2 + (Y / 6.5) ** 2))
            img.a[y * w + x] = clamp(body + head) * (1 - smoothstep(26.0, 31.0, abs(Y) * 2.0)) * (1 - smoothstep(122.0, 127.5, X))
    return img.save("trail.png")


def settle():
    w, h = 256, 64
    img = white(w, h)
    top_n = Noise(32601, 16, 1)
    puff = Noise(32602, 32, 8)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            ty = 22.0 + 9.0 * top_n.fbm(X / 16.0, 0.5, 3)
            v = smoothstep(ty - 12.0, ty + 14.0, Y)
            v *= 1.0 - (1.0 - (0.82 + 0.18 * puff.fbm(X / 8, Y / 8, 2))) * (1 - smoothstep(ty + 6.0, ty + 18.0, Y))
            if Y > ty + 18.0:
                v = 1.0
            img.a[y * w + x] = clamp(v)
    return img.save("settle.png")


# --- Checks ---------------------------------------------------------------------------------------------------------

FILES = {"body.png": (256, 256), "frame.png": (64, 256), "frame_outer.png": (64, 256), "top.png": (256, 64),
         "base.png": (256, 32), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64), "corner_bl.png": (64, 64),
         "corner_br.png": (64, 64), "crest.png": (128, 128), "glow.png": (128, 128), "windmill.png": (128, 128),
         "blades.png": (128, 128), "skull.png": (128, 128), "seed.png": (32, 32), "ember.png": (32, 32),
         "mote.png": (32, 32), "glint.png": (32, 32), "tab.png": (128, 32), "tab_selected.png": (128, 32),
         "button.png": (128, 32), "button_plain.png": (128, 32), "button_danger.png": (128, 32), "edge.png": (64, 16),
         "line.png": (64, 16), "totem.png": (64, 256), "totem_cap.png": (128, 64), "lace.png": (32, 8),
         "dust.png": (64, 64), "sun.png": (64, 128), "kodo.png": (512, 128), "trail.png": (128, 32),
         "settle.png": (256, 64)}

WHITE = ["glow.png", "ember.png", "mote.png", "glint.png", "edge.png", "line.png", "dust.png", "sun.png", "kodo.png",
         "trail.png", "settle.png"]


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
                       ("totem.png", (False,)), ("settle.png", (True,))):
        for across in ways:
            ok &= check_seam(name, across)
    for name in ("crest.png", "glow.png", "windmill.png", "blades.png", "skull.png", "seed.png", "mote.png", "glint.png",
                 "ember.png", "corner_tl.png", "corner_tr.png", "corner_bl.png", "corner_br.png", "dust.png",
                 "totem_cap.png", "sun.png"):
        ok &= check_edges(name, (("bottom",) if name in ("windmill.png", "totem_cap.png") else
                                 ("top", "bottom") if name == "sun.png" else ()))
    for name, sides in (("top.png", ("left", "right")), ("base.png", ("left", "right")),
                        ("frame.png", ("top", "bottom")), ("frame_outer.png", ("top", "bottom")),
                        ("totem.png", ("top", "bottom")), ("line.png", ("left", "right")),
                        ("edge.png", ("left", "right", "top")), ("settle.png", ("left", "right", "bottom")),
                        ("lace.png", ("left", "right")), ("trail.png", ())):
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
    good = 0.24 < lu < 0.4 and cov > 0.99 and all(abs(col[c] - BODY_MEAN[c]) < 0.01 for c in range(3))
    print("  body.png  mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
        col[0], col[1], col[2], lu, cov, "" if good else "  <-- FAILS"))
    ok &= good
    for name in ("tab.png", "tab_selected.png", "button_plain.png", "button.png", "button_danger.png"):
        col, lu, cov = stats(name)
        good = lu < 0.42 and cov > 0.85
        print("  plate %-17s mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
            name, col[0], col[1], col[2], lu, cov, "" if good else "  <-- FAILS"))
        ok &= good
    # The settle bank's bottom row is solid; the sun band is brightest down its middle; the trail's head is its right end;
    # each of the kodo's four frames holds something and nothing crosses into the next.
    w, h, px = read_rgba("settle.png")
    good = min(px[(h - 1) * w + x][3] for x in range(w)) == 255
    print("  settle.png bottom row solid%s" % ("" if good else "  <-- FAILS"))
    ok &= good
    w, h, px = read_rgba("sun.png")
    good = all(px[y * w + 32][3] >= px[y * w + 8][3] for y in range(h))
    print("  sun.png brightest down its middle%s" % ("" if good else "  <-- FAILS"))
    ok &= good
    w, h, px = read_rgba("trail.png")
    left = sum(px[y * w + x][3] for y in range(h) for x in range(0, 40))
    right = sum(px[y * w + x][3] for y in range(h) for x in range(88, 128))
    good = right > left * 3
    print("  trail.png head at its right end (%d vs %d)%s" % (right, left, "" if good else "  <-- FAILS"))
    ok &= good
    w, h, px = read_rgba("kodo.png")
    for k in range(4):
        x0 = 128 * k
        have = sum(px[y * w + x][3] for y in range(h) for x in range(x0 + 2, x0 + 126)) / 255
        edge_ = max(px[y * w + x][3] for y in range(h) for x in (x0, x0 + 127))
        edge_ = max(edge_, max(px[y * w + x][3] for x in range(x0, x0 + 128) for y in (0, h - 1)))
        good = have > 1500 and edge_ < 10
        print("  kodo.png frame %d: %d px drawn, edge alpha %d%s" % (k, have, edge_, "" if good else "  <-- FAILS"))
        ok &= good
    return ok


PREVIEWS = ["crest.png", "skull.png", "windmill.png", "totem_cap.png"]

MAKERS = [kodo, body, frame, top, base, corners, crest, glow, windmill, blades, skull, seed, mote, glint, ember, tabs,
          buttons, line, edge, totem, totem_cap, lace, dust, sun, trail, settle]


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
