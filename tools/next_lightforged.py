#!/usr/bin/env python3
# Makes the Races - Lightforged Draenei theme's art (a BetterBags Next theme): the Army of the Light, draenei reforged by
# the Light aboard the Vindicaar. Alabaster and white, radiant gold, glowing golden runes; the Vindicaar's holy gold and
# armor of empyrium; the Gift of the Naaru's golden sigil. Refined draenic and naaru shapes: angular crystalline forms,
# sweeping crescents, eight-pointed naaru stars, rune circles of concentric rings and inscribed triangles; a little pale
# naaru blue-teal light, in crystals only. Dark burnished empyrium for the body; a slim gold rail with lightforged plates
# and a naaru crystal down the inner side; a gold cornice of crystalline points and faint sunburst rays along the top and
# a gold band with a glowing rune inlay along the bottom; the Army of the Light's sigil (a naaru star between two
# crescent wings, a crystal at its heart); gold brackets drawn for each corner; a floating naaru crystal; rune circles
# and light (glow, halo, sigil, shafts, motes, the beam, trace, heat and pillar of the animations); bronze and gold tabs
# and buttons. Everything is lit from the top left: gold is drawn as one height field of round bars and faceted forged
# shapes, its coverage supersampled 4 x 4 at its edges, and shaded; crystals are shaded facet by facet. Art in its own
# colours is drawn untinted; light (glow, halo, sigil, shaft, mote, beam, trace, heat, pillar) is white, its shape in
# the alpha, so the theme tints it. Every random source is seeded: runs are byte-identical. Standard library only. Run
# from the addon's root:
#   python3 tools/next_lightforged.py              (everything, then the checks)
#   python3 tools/next_lightforged.py body crest   (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Lightforged")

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


def star_points(cx, cy, r_card, r_diag, r_in, turn=0.0):
    """An eight-pointed naaru star: points r_card out at the four cardinal directions, r_diag at the diagonals, r_in
    between them (a 16-point polygon), turned turn degrees."""
    pts = []
    for k in range(16):
        a = math.radians(turn - 90 + k * 22.5)
        r = (r_card if k % 4 == 0 else r_diag) if k % 2 == 0 else r_in
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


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


# --- Gold -----------------------------------------------------------------------------------------------------------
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
        """(signed distance to the gold, its height) at (x, y)."""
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
        material = material or GOLD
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


# --- Checks ---------------------------------------------------------------------------------------------------------

def read_back(name):
    """The (luminance, alpha) of each pixel of a file this wrote, as rows (straight from its scanlines, filter 0)."""
    w, h, px = read_rgba(name)
    rows = []
    for y in range(h):
        rows.append([(p[0] * 0.3 + p[1] * 0.59 + p[2] * 0.11, p[3]) for p in px[y * w:(y + 1) * w]])
    return w, h, rows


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


def check_seam(name, across):
    """A tiled file's last row (or column) must run on into its first no more sharply than its rows do into each other."""
    w, h, rows = read_back(name)
    lines = [[rows[y][x] for y in range(h)] for x in range(w)] if across else rows

    def diff(a, b):
        return sum(abs(p[0] - q[0]) + abs(p[1] - q[1]) for p, q in zip(a, b)) / len(a)

    inner = sum(diff(lines[i], lines[i + 1]) for i in range(len(lines) - 1)) / (len(lines) - 1)
    worst = max(diff(lines[i], lines[i + 1]) for i in range(len(lines) - 1))
    seam = diff(lines[-1], lines[0])
    ok = seam <= max(worst, inner * 3)
    print("  seam %-16s %s: seam %.2f, rows %.2f on average, %.2f at most%s" % (
        name, "across" if across else "down", seam, inner, worst, "" if ok else "  <-- FAILS"))
    return ok


def check_edges(name, open_sides=(), limit=10):
    """Nothing may reach an edge it should not: its outermost rows and columns all but clear (alpha out of 255)."""
    w, h, rows = read_back(name)
    sides = {"top": [p[1] for p in rows[0]], "bottom": [p[1] for p in rows[-1]],
             "left": [rows[y][0][1] for y in range(h)], "right": [rows[y][-1][1] for y in range(h)]}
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
    for y in range(h):
        row = px[y * w + x0:y * w + x1]
        if any(p != row[0] for p in row):
            print("  middle %-14s varies along row %d  <-- FAILS" % (name, y))
            return False
    print("  middle %-14s uniform from %d to %d" % (name, x0, x1))
    return True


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


def stats(name):
    """Average colour over what is drawn (alpha weighted), luminance, and coverage (mean alpha)."""
    w, h, px = read_rgba(name)
    ta = sum(p[3] for p in px) or 1
    r = sum(p[0] * p[3] for p in px) / ta / 255
    g = sum(p[1] * p[3] for p in px) / ta / 255
    b = sum(p[2] * p[3] for p in px) / ta / 255
    return (r, g, b), 0.3 * r + 0.59 * g + 0.11 * b, ta / 255 / (w * h)


# --- Materials ------------------------------------------------------------------------------------------------------
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55.

BODY_MEAN = (0.14, 0.10, 0.05)
# Lightforged gold: its middle toward (0.72, 0.53, 0.17), lit (230, 180, 60) and up to holy white.
GOLD = [(0.0, (0.13, 0.08, 0.02)), (0.3, (0.43, 0.29, 0.08)), (0.55, (0.72, 0.53, 0.17)), (0.8, (0.95, 0.78, 0.33)),
        (1.0, (1.0, 0.97, 0.88))]
# Dark bronze plate.
BRONZE = [(0.0, (0.03, 0.02, 0.006)), (0.3, (0.075, 0.052, 0.02)), (0.55, (0.135, 0.095, 0.04)),
          (0.8, (0.25, 0.18, 0.08)), (1.0, (0.55, 0.42, 0.20))]
# Rich gold-bronze enamel (Primary, the chosen tab): dark enough that ivory text reads on it.
RICH = [(0.0, (0.09, 0.055, 0.012)), (0.3, (0.22, 0.14, 0.035)), (0.55, (0.36, 0.24, 0.065)),
        (0.8, (0.56, 0.40, 0.13)), (1.0, (0.95, 0.83, 0.52))]
DANGER = [(0.0, (0.10, 0.015, 0.01)), (0.3, (0.25, 0.04, 0.025)), (0.55, (0.40, 0.08, 0.045)),
          (0.8, (0.60, 0.20, 0.10)), (1.0, (1.0, 0.72, 0.52))]
# A naaru crystal: pale teal to white.
CRYSTAL = [(0.0, (0.10, 0.28, 0.36)), (0.3, (0.28, 0.58, 0.68)), (0.55, (0.55, 0.86, 0.94)), (0.8, (0.82, 0.97, 1.0)),
           (1.0, (1.0, 1.0, 1.0))]
# The large crystal's: a little deeper, so its facets read.
CRYSTAL_DEEP = [(0.0, (0.07, 0.22, 0.30)), (0.3, (0.22, 0.50, 0.62)), (0.55, (0.45, 0.78, 0.88)),
                (0.8, (0.72, 0.93, 0.98)), (1.0, (0.97, 1.0, 1.0))]
GOLD_LIGHT = (0.90, 0.71, 0.24)       # (230, 180, 60)
RUNE_GOLD = (1.0, 0.84, 0.39)         # (255, 215, 100)
HOLY = (1.0, 0.98, 0.92)              # (255, 250, 235)
IVORY = (0.94, 0.91, 0.84)            # (240, 232, 214)
DEEP_BRONZE = (0.43, 0.31, 0.12)      # (110, 78, 30)
NAARU = (0.55, 0.86, 0.94)            # (140, 220, 240)
SHADE = (0.03, 0.018, 0.004)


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


def strokes(img, lines, core=0.95, width=0.65, halo=0.4, spread=3.0, col=(1.0, 1.0, 1.0), hot=None, window=None):
    """Draws lines as glowing strokes: a fine bright core and a soft halo (window(x, y) scales it)."""
    for y in range(img.h):
        for x in range(img.w):
            X, Y = x + 0.5, y + 0.5
            d = lines.dist(X, Y)
            if d > spread * 3:
                continue
            a = core * clamp(0.5 - (d - width) / 0.9) + halo * math.exp(-(d / spread) ** 2)
            if window is not None:
                a *= window(X, Y)
            if a > 0.002:
                c = col if hot is None else mix(col, hot, clamp(0.5 - (d - width * 0.5) / 0.7))
                img.over(y * img.w + x, c, clamp(a))


# Draenic runes: angular glyphs in a box -1..1 (u across, v down), as polylines.
def _hexagon(r):
    return [(r * math.cos(math.radians(30 + 60 * k)), r * math.sin(math.radians(30 + 60 * k))) for k in range(7)]


GLYPHS = [
    [[(-0.8, 0.8), (0.0, -0.9), (0.8, 0.8), (-0.8, 0.8)], [(0.0, 0.05), (0.0, 0.5)]],
    [[(0.0, -1.0), (0.7, 0.0), (0.0, 1.0), (-0.7, 0.0), (0.0, -1.0)], [(0.0, -0.45), (0.0, 0.45)]],
    [[(-0.8, -0.7), (0.0, -0.05), (0.8, -0.7)], [(-0.8, 0.25), (0.0, 0.9), (0.8, 0.25)]],
    [[(0.0, -1.0), (0.0, 1.0)], [(0.0, -0.2), (0.7, -0.85)], [(0.0, 0.35), (-0.7, -0.3)]],
    [_hexagon(0.8), [(-0.69, 0.0), (0.69, 0.0)]],
    [[(-0.8, -0.9), (0.0, -0.1), (0.8, -0.9)], [(0.0, -0.1), (0.0, 1.0)], [(-0.5, 0.55), (0.5, 0.55)]],
    [[(-0.8, -0.8), (0.8, -0.3), (-0.8, 0.3), (0.8, 0.8)]],
    [[(-0.75, 1.0), (0.0, -1.0), (0.75, 1.0)], [(-0.4, 0.25), (0.4, 0.25)]],
]


def glyph(k, cx, cy, size, ux=1.0, uy=0.0):
    """Rune k at (cx, cy), size its half height, its u axis along (ux, uy) (its v axis a quarter turn clockwise)."""
    vx, vy = -uy, ux
    return [[(cx + (u * ux + v * vx) * size, cy + (u * uy + v * vy) * size) for u, v in pl]
            for pl in GLYPHS[k % len(GLYPHS)]]


def ring_runes(lines, cx, cy, r, count, size, first=0):
    """count runes round a circle of radius r, each upright to the outside."""
    for k in range(count):
        a = -math.pi / 2 + TAU * k / count
        for pl in glyph(first + k * 3, cx + r * math.cos(a), cy + r * math.sin(a), size, -math.sin(a), math.cos(a)):
            lines.add(pl)


def crystal_shade(img, sdf, box, slope=0.8, gain=1.25, gold=0.4, spec=0.9, gloss=18, inner=0.25, material=None):
    """A faceted crystal: sdf (a convex polygon's), its height -sdf times slope (a roof of flat facets); each pixel
    lit from the top left by its facet's normal on the crystal ramp, facets turned away taking a gold reflection, a
    white glint, a soft light from deep inside; coverage supersampled 4 x 4 at its edge."""
    material = material or CRYSTAL
    x0, y0, x1, y1 = box
    for y in range(max(0, int(y0) - 1), min(img.h, int(math.ceil(y1)) + 2)):
        for x in range(max(0, int(x0) - 1), min(img.w, int(math.ceil(x1)) + 2)):
            X, Y = x + 0.5, y + 0.5
            d = sdf(X, Y)
            if d > 1.25:
                continue
            if d < -1.25:
                cv = 1.0
            else:
                n = 0
                for j in range(4):
                    for i in range(4):
                        if sdf(X + (i + 0.5) / 4 - 0.5, Y + (j + 0.5) / 4 - 0.5) < 0:
                            n += 1
                cv = n / 16.0
            if cv <= 0:
                continue

            def H(px, py):
                return max(0.0, -sdf(px, py)) * slope

            if d < -0.6:
                gx = H(X + 0.5, Y) - H(X - 0.5, Y)
                gy = H(X, Y + 0.5) - H(X, Y - 0.5)
            else:
                # At the rim, the facet's slope from just inside it.
                e = 0.5
                gx = (max(0.0, -sdf(X + e, Y)) - max(0.0, -sdf(X - e, Y))) * slope
                gy = (max(0.0, -sdf(X, Y + e)) - max(0.0, -sdf(X, Y - e))) * slope
            nx, ny = -gx, -gy
            ln = math.sqrt(nx * nx + ny * ny + 1.0)
            nx, ny, nz = nx / ln, ny / ln, 1.0 / ln
            diff = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
            col = ramp(material, 0.55 + (diff - LIGHT[2]) * gain)
            col = mix(col, (0.92, 0.70, 0.28), gold * clamp((LIGHT[2] - diff) * 2.2))
            col = mix(col, (0.95, 1.0, 1.0), inner * clamp(-d / 6.0) ** 1.5)
            hv = max(0.0, nx * HALF[0] + ny * HALF[1] + nz * HALF[2])
            s = spec * hv ** gloss
            col = (min(1, col[0] + s), min(1, col[1] + s), min(1, col[2] + s))
            img.over(y * img.w + x, col, cv)


def bipyramid(cx, cy, hw, hh, shoulder=0.35, lean=0.0):
    """An elongated crystal pointed both ends: a hexagon hw half wide, hh half tall, its sides upright between
    shoulder * hh above and below the middle; lean shifts its top point across."""
    return [(cx + lean, cy - hh), (cx + hw, cy - hh * shoulder), (cx + hw * 0.96, cy + hh * shoulder),
            (cx - lean * 0.5, cy + hh), (cx - hw * 0.96, cy + hh * shoulder), (cx - hw, cy - hh * shoulder)]


def crescent_sdf(cx, cy, r0, r1, a0, a1, half_w, mirror=False):
    """A sweeping crescent round (cx, cy): along an arc from a0 to a1 degrees (0 right, clockwise on screen) its radius
    going from r0 to r1, its half width swelling to half_w in the middle and to a point at each end. mirror: reflected
    across the upright through cx."""
    def at(s):
        a = math.radians(lerp(a0, a1, s))
        r = lerp(r0, r1, s)
        return cx + r * math.cos(a), cy + r * math.sin(a)

    ends = (at(0.0), at(1.0))

    def sdf(x, y):
        if mirror:
            x = 2 * cx - x
        dx, dy = x - cx, y - cy
        a = math.degrees(math.atan2(dy, dx))
        while a < a0 - 180:
            a += 360
        while a > a0 + 180:
            a -= 360
        s = (a - a0) / (a1 - a0)
        if 0 <= s <= 1:
            hw = half_w * math.sin(math.pi * s) ** 0.8
            return abs(math.hypot(dx, dy) - lerp(r0, r1, s)) - hw
        return min(math.hypot(x - ex, y - ey) for ex, ey in ends) + 0.0

    R = max(r0, r1) + half_w + 1
    return sdf, (cx - R, cy - R, cx + R, cy + R)


def wrap_d(a, period):
    return ((a + period / 2) % period) - period / 2


# --- Resting art ----------------------------------------------------------------------------------------------------

# The body, 256 x 256, opaque, tiled both ways: dark burnished empyrium plating. A warm dark bronze ground with broad
# burnished tones, a fine horizontal brushed grain; large angular panel seams (shallow grooves, their far walls catching
# the light from the top left); a few faint engraved golden draenic inscriptions and a rune circle. Noise repeats over
# 256 and every line has copies a tile either way, so it tiles exactly. The ground is rescaled so the whole averages
# BODY_MEAN.
BODY_SEAMS = [[(0, 40), (256, 40)], [(0, 168), (104, 168), (128, 146), (152, 168), (256, 168)], [(64, 40), (64, 168)],
              [(196, 168), (196, 296)]]


def body_engraving():
    pts = []
    # An inscription under the upper seam, ruled above and below with angular ends.
    for k in range(7):
        pts += glyph(k * 3 + 1, 88 + 14 * k, 56, 3.6)
    pts += [[(80, 50.5), (84, 48.5), (180, 48.5), (184, 50.5)], [(80, 61.5), (84, 63.5), (180, 63.5), (184, 61.5)]]
    # A second in the lower panel, left of its seam.
    for k in range(6):
        pts += glyph(k * 5 + 2, 30 + 14 * k, 214, 3.6)
    pts += [[(22, 208.5), (26, 206.5), (108, 206.5), (112, 208.5)], [(22, 219.5), (26, 221.5), (108, 221.5),
                                                                       (112, 219.5)]]
    # A small rune circle: two rings, an inscribed triangle.
    cx, cy = 150.0, 104.0
    pts.append(circle_pts(cx, cy, 13.0))
    pts.append(circle_pts(cx, cy, 10.5))
    tri = [(cx + 10.5 * math.cos(math.radians(-90 + 120 * k)), cy + 10.5 * math.sin(math.radians(-90 + 120 * k)))
           for k in range(4)]
    pts.append(tri)
    pts.append(circle_pts(cx, cy, 2.2, 12))
    return pts


def body():
    s = 256
    n = s * s
    tone = Noise(9101, 4, 4)
    tone2 = Noise(9102, 8, 8)
    grain = Noise(9103, 4, 128)
    grain2 = Noise(9104, 8, 256)
    mott = Noise(9105, 16, 16)
    seams = Lines(margin=6)
    for p in BODY_SEAMS:
        seams.add_tiled(p, s, s)
    seams.build(s, s)
    engr = Lines(margin=6)
    for p in body_engraving():
        engr.add_tiled(p, s, s)
    engr.build(s, s)
    sd = [0.0] * n
    ed = [0.0] * n
    H = [0.0] * n
    for y in range(s):
        for x in range(s):
            i = y * s + x
            d = seams.dist(x + 0.5, y + 0.5)
            e = engr.dist(x + 0.5, y + 0.5)
            sd[i], ed[i] = d, e
            H[i] = -1.1 * math.exp(-(d / 1.15) ** 2) - 0.35 * math.exp(-(e / 0.6) ** 2)
    base = [None] * n
    for y in range(s):
        for x in range(s):
            i = y * s + x
            gx = (H[y * s + (x + 1) % s] - H[y * s + (x - 1) % s]) * 0.5
            gy = (H[((y + 1) % s) * s + x] - H[((y - 1) % s) * s + x]) * 0.5
            nx, ny = -gx, -gy
            ln = math.sqrt(nx * nx + ny * ny + 1.0)
            diff = (nx * LIGHT[0] + ny * LIGHT[1] + LIGHT[2]) / ln
            t = 0.5 + 0.5 * tone.fbm(x / 64, y / 64, 3)
            t = clamp(0.5 + 0.7 * (t - 0.5) + 0.15 * tone2.fbm(x / 32 + 2, y / 32 + 1, 2))
            col = mix((0.10, 0.07, 0.032), (0.185, 0.134, 0.063), t)
            k = 1 + 0.07 * grain.fbm(x / 64, y / 2, 2) + 0.04 * grain2.fbm(x / 32, y, 2)
            k *= 1 + 0.05 * mott.fbm(x / 16, y / 16, 2)
            k *= 1 + (diff - LIGHT[2]) * 1.6
            k *= 1 - 0.35 * math.exp(-(sd[i] / 0.7) ** 2)
            base[i] = (col[0] * k, col[1] * k, col[2] * k)
    # The engraving: faint gold in its lines.
    eng_col = (0.66, 0.48, 0.17)
    ea = [0.32 * cover(ed[i] - 0.5, 0.9) + 0.06 * math.exp(-(ed[i] / 2.2) ** 2) for i in range(n)]
    img = Image(s, s, (0.0, 0.0, 0.0, 1.0))
    chans = [img.r, img.g, img.b]
    for c in range(3):
        s1 = sum(base[i][c] * (1 - ea[i]) for i in range(n)) / n
        s2 = sum(eng_col[c] * ea[i] for i in range(n)) / n
        k = (BODY_MEAN[c] - s2) / s1
        chans[c][:] = [base[i][c] * k * (1 - ea[i]) + eng_col[c] * ea[i] for i in range(n)]
    print("  body mean RGB (%.4f, %.4f, %.4f)" % (sum(img.r) / n, sum(img.g) / n, sum(img.b) / n))
    return img.save("body.png")


# The rail, 32 x 256, repeating down the bag's inner side (drawn 24 wide): a slim polished gold bar down RAIL_X between
# two fine gold lines; faceted lightforged plates on it (a long one at 0, small ones at 64 and 192, spurs out of the long
# one), and at RAIL_GEM a pale naaru crystal set in a gold cup. Transparent round it.
RAIL_W, RAIL_H, RAIL_X, RAIL_GEM = 32, 256, 16.0, 128.0


def plate_poly(cx, cy, hw, hh, cut):
    return [(cx, cy - hh), (cx + hw, cy - hh + cut), (cx + hw, cy + hh - cut), (cx, cy + hh), (cx - hw, cy + hh - cut),
            (cx - hw, cy - hh + cut)]


def rail():
    w, h = RAIL_W, RAIL_H
    X = RAIL_X
    img = Image(w, h)
    iron = Iron()
    iron.bar([(X, -8), (X, h + 8)], 1.7, z=0.4)
    for sd in (-1, 1):
        iron.bar([(X + sd * 4.6, -8), (X + sd * 4.6, h + 8)], 0.6, z=0.15)
    iron.facets(plate_poly(X, 0.0, 6.5, 15.0, 6.5), bevel=0.6, top=0.4, z=0.7, ridge=0.42)
    for sd in (-1, 1):
        iron.facets([(X + sd * 6.0, -4.0), (X + sd * 10.5, 0.0), (X + sd * 6.0, 4.0)], bevel=0.5, top=0.3, z=0.6,
                    ridge=0.4)
    for cy in (64.0, 192.0):
        iron.facets(plate_poly(X, cy, 4.6, 9.5, 4.6), bevel=0.6, top=0.4, z=0.7, ridge=0.42)
    # The crystal's cup: a crescent under it, two small points rising from its horns.
    gy = RAIL_GEM
    cup = lambda x, y: max(math.hypot(x - X, y - (gy + 3.0)) - 6.6, 6.2 - math.hypot(x - X, y - (gy - 0.6)))
    iron.shape(cup, (X - 7, gy - 4, X + 7, gy + 10), bevel=0.8, top=0.6, z=0.6, ridge=0.2)
    for sd in (-1, 1):
        iron.facets([(X + sd * 4.6, gy + 1.6), (X + sd * 6.6, gy - 4.5), (X + sd * 7.4, gy + 1.2)], bevel=0.4, top=0.3,
                    z=0.6, ridge=0.35)
    iron.tile(py=h)
    iron.build(w, h)
    glow_at(img, X, gy - 3.0, 4.5, 0.45, NAARU, cut=12)
    grain = Noise(9201, 8, 64)
    iron.draw(img, GOLD, shade=0.5, offset=(1.0, 1.4), blur=0.9, spec=0.6,
              tone=lambda x, y: 0.03 * grain.at(x / 4, y / 4))
    sdf, box = convex_sdf(bipyramid(X, gy - 3.0, 3.4, 8.2, 0.3))
    crystal_shade(img, sdf, box, slope=0.9, gold=0.35, inner=0.3)
    glow_at(img, X - 1.0, gy - 6.0, 1.0, 0.55, HOLY, cut=2.5)
    return img.save("rail.png")


# The cornice along the top, 128 x 32, repeating along (drawn 24 tall): a slim gold band along the top with a finer line
# under it; hanging from it a faceted crystalline point every 64 (CROWN_POINTS) and a smaller one between, fine gold
# scallops between them meeting in points, a gold stud over each big point; faint sunburst rays fanning down from the
# big points. Transparent below.
CROWN_POINTS = (16.0, 80.0)


def crown():
    w, h = 128, 32
    img = Image(w, h)
    # The rays first, behind the gold: thin fans of warm light round the down direction from each big point.
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            a = 0.0
            for cx in CROWN_POINTS:
                dx, dy = wrap_d(X - cx, w), Y - 5.0
                r = math.hypot(dx, dy)
                if r < 1:
                    continue
                ang = math.atan2(dx, dy)
                ray = 0.0
                for k in range(-4, 5):
                    ray += (0.55 if k % 2 == 0 else 0.3) * math.exp(-((ang - k * 0.17) / 0.028) ** 2)
                ray *= math.exp(-(ang / 0.75) ** 2)
                a += ray * smoothstep(13.0, 18.0, r)
                a += 0.12 * math.exp(-((dx / 7.0) ** 2 + ((Y - 18) / 6.0) ** 2))
            a *= 0.38 * (1 - smoothstep(20.0, 31.0, Y))
            if a > 0.003:
                img.over(y * w + x, (1.0, 0.93, 0.72), clamp(a))
    iron = Iron()
    iron.bar([(-8, 2.6), (w + 8, 2.6)], 1.7, z=0.4)
    iron.bar([(-8, 6.4), (w + 8, 6.4)], 0.6, z=0.2)
    for cx in CROWN_POINTS:
        iron.facets([(cx - 5.5, 4.6), (cx + 5.5, 4.6), (cx, 19.0)], bevel=0.5, top=0.4, z=0.6, ridge=0.5)
        iron.dome(cx, 2.6, 2.0, 0.5)
        small = cx + 32
        iron.facets([(small - 3.2, 5.6), (small + 3.2, 5.6), (small, 12.5)], bevel=0.5, top=0.3, z=0.5, ridge=0.45)
        for a, b in ((cx, small), (small, cx + 64)):
            ha = 5.0 if a in CROWN_POINTS else 3.0
            hb = 3.0 if a in CROWN_POINTS else 5.0
            pts = bezier((a + ha, 7.0), (a + ha + 5, 12.0), (b - hb - 5, 12.0), (b - hb, 7.0), 18)
            iron.bar(pts, 0.55, z=0.2)
            mid = (a + b) / 2
            iron.facets([(mid - 1.6, 11.6), (mid + 1.6, 11.6), (mid, 15.0)], bevel=0.4, top=0.3, z=0.35, ridge=0.4)
    iron.tile(px=w)
    iron.build(w, h)
    grain = Noise(9301, 32, 8)
    iron.draw(img, GOLD, shade=0.5, offset=(0.9, 1.3), blur=0.8, spec=0.6,
              tone=lambda x, y: 0.03 * grain.at(x / 4, y / 4))
    for cx in CROWN_POINTS:
        glow_at(img, cx, 19.5, 1.2, 0.5, HOLY, cut=3.0)
    return img.save("crown.png")


# The trim, 128 x 16, repeating along (drawn 10 tall): a slim gold band (rows 2 to 14) with rounded rims, a dark channel
# down its middle inlaid with glowing gold draenic runes: a diamond every 32, small runes between.
def trim():
    w, h = 128, 16
    img = Image(w, h)
    cy = 8.0
    grain = Noise(9401, 32, 4)

    def band_cov(x, y):
        return clamp(6.0 + 0.5 - abs(y - cy))

    shadow(img, (0, 0, w, h), band_cov, (0.0, 1.2), 0.8, 0.45)

    def band(x, y):
        a = abs(y - cy)
        hh = 0.5 + 0.3 * math.sin(clamp((a - 3.3) / 2.7) * math.pi) - 0.25 * smoothstep(3.6, 3.0, a)
        return band_cov(x, y), hh, 0.3 * math.exp(-((a - 3.2) / 0.45) ** 2)

    relief(img, (0, 0, w, h), band, GOLD, depth=3, gain=1.15, spec=0.55, gloss=22,
           tone=lambda x, y: 0.03 * grain.fbm(x / 6, y / 3, 2) - 0.04)
    for y in range(h):
        for x in range(w):
            a = abs(y + 0.5 - cy)
            k = clamp(3.0 - a + 0.5)
            if k > 0:
                img.over(y * w + x, (0.06, 0.035, 0.01), 0.95 * k)
                img.darken(y * w + x, 0.35 * clamp(1 - (y + 0.5 - (cy - 3.0)) / 2.0))
    lines = Lines(margin=6)
    for k in range(-1, 9):
        x0 = 16 * k + 8
        if k % 2 == 0:
            lines.add([(x0, cy - 2.0), (x0 + 1.8, cy), (x0, cy + 2.0), (x0 - 1.8, cy), (x0, cy - 2.0)])
        else:
            lines.add([(x0 - 1.9, cy + 1.7), (x0, cy - 1.9), (x0 + 1.9, cy + 1.7), (x0 - 1.9, cy + 1.7)])
        for sx in (-4.5, 4.5):
            lines.add([(x0 + sx, cy - 0.01), (x0 + sx, cy + 0.01)])
    lines.build(w, h)
    strokes(img, lines, core=0.95, width=0.35, halo=0.4, spread=1.6, col=RUNE_GOLD, hot=HOLY,
            window=lambda x, y: clamp(3.4 - abs(y - cy)))
    return img.save("trim.png")


# The crest, 128 x 128: the Army of the Light's sigil. A faceted gold eight-pointed naaru star (long cardinal points,
# shorter diagonal ones) on a fine gold ring at CREST_C; two sweeping gold crescent wings either side of it, a finer
# crescent inside each; a pale naaru crystal at the star's heart. Nothing reaches its edges.
CREST_C = (64.0, 62.0)


def crest():
    s = 128
    img = Image(s, s)
    cx, cy = CREST_C
    iron = Iron()
    iron.bar(circle_pts(cx, cy, 24.0), 0.9, z=0.2)
    star = star_points(cx, cy, 31.0, 20.0, 10.0)
    iron.shape(lambda x, y: sd_poly(x, y, star), (cx - 32, cy - 32, cx + 32, cy + 32), bevel=0.6, top=0.4, z=0.6,
               ridge=0.42)
    for mirror in (False, True):
        sdf, box = crescent_sdf(cx, cy, 38.0, 47.0, 118.0, 252.0, 4.4, mirror)
        if mirror:
            box = (2 * cx - box[2], box[1], 2 * cx - box[0], box[3])
        iron.shape(sdf, box, bevel=1.2, top=0.8, z=0.4, ridge=0.25)
        sdf, box = crescent_sdf(cx, cy, 32.0, 35.5, 138.0, 228.0, 1.7, mirror)
        if mirror:
            box = (2 * cx - box[2], box[1], 2 * cx - box[0], box[3])
        iron.shape(sdf, box, bevel=0.9, top=0.6, z=0.3, ridge=0.2)
    iron.build(s, s)
    glow_at(img, cx, cy, 26.0, 0.22, (1.0, 0.85, 0.45), cut=46)
    grain = Noise(9501, 16, 16)
    iron.draw(img, GOLD, shade=0.55, offset=(1.2, 1.7), blur=1.1, spec=0.6,
              tone=lambda x, y: 0.03 * grain.fbm(x / 6, y / 6, 2))
    glow_at(img, cx, cy, 6.0, 0.55, NAARU, cut=12)
    sdf, box = convex_sdf(bipyramid(cx, cy, 4.6, 8.6, 0.28))
    crystal_shade(img, sdf, box, slope=0.9, gold=0.3, inner=0.35)
    glow_at(img, cx - 1.2, cy - 4.0, 1.1, 0.6, HOLY, cut=2.6)
    return img.save("crest.png")


# A soft round glow, 128 x 128, white (its shape in the alpha; tinted, added), fading to nothing before its edges.
def glow():
    s = 128
    img = white(s, s)
    c = s / 2
    for y in range(s):
        for x in range(s):
            r = math.hypot(x + 0.5 - c, y + 0.5 - c) / c
            a = (math.exp(-(r / 0.42) ** 2) * 0.85 + 0.15 * math.exp(-(r / 0.16) ** 2)) * (1 - smoothstep(0.82, 0.98, r))
            img.a[y * s + x] = clamp(a)
    return img.save("glow.png")


def ring_window(c, r0, r1):
    return lambda x, y: 1 - smoothstep(r0, r1, math.hypot(x - c, y - c))


# A thin rune ring, 128 x 128, white (tinted, added; it spins): two fine concentric circles with sixteen small runes
# between them, a hexagram inscribed inside and a small inner circle; a fine bright stroke and a soft glow.
def halo():
    s = 128
    c = s / 2
    img = white(s, s)
    lines = Lines(margin=9)
    lines.add(circle_pts(c, c, 54.0))
    lines.add(circle_pts(c, c, 45.0))
    ring_runes(lines, c, c, 49.5, 16, 2.4)
    for k in range(2):
        tri = [(c + 43.0 * math.cos(math.radians(-90 + 180 * k + 120 * j)),
                c + 43.0 * math.sin(math.radians(-90 + 180 * k + 120 * j))) for j in range(4)]
        lines.add(tri)
    lines.add(circle_pts(c, c, 21.5))
    lines.build(s, s)
    strokes(img, lines, core=1.0, width=0.55, halo=0.35, spread=2.2, window=ring_window(c, 59.0, 63.0))
    return img.save("halo.png")


# The closing sigil, 256 x 256, white (tinted, added; it turns): three concentric rings, a ring of twenty-four runes
# between the outer two, an eight-pointed star ({8/3}) inscribed, a small inner ring with a triangle, and short ticks
# radiating round the outside (every fourth longer); bright lines, a soft glow round them.
def sigil():
    s = 256
    c = s / 2
    img = white(s, s)
    lines = Lines(margin=10)
    for r in (112.0, 99.0, 64.0):
        lines.add(circle_pts(c, c, r))
    ring_runes(lines, c, c, 105.5, 24, 3.6, first=1)
    star = [(c + 97.0 * math.cos(math.radians(-90 + 135 * k)), c + 97.0 * math.sin(math.radians(-90 + 135 * k)))
            for k in range(9)]
    lines.add(star)
    lines.add(circle_pts(c, c, 26.0))
    tri = [(c + 26.0 * math.cos(math.radians(-90 + 120 * j)), c + 26.0 * math.sin(math.radians(-90 + 120 * j)))
           for j in range(4)]
    lines.add(tri)
    for k in range(48):
        a = TAU * k / 48
        r1 = 121.0 if k % 4 == 0 else 118.0
        lines.add([(c + 114.5 * math.cos(a), c + 114.5 * math.sin(a)), (c + r1 * math.cos(a), c + r1 * math.sin(a))])
    lines.build(s, s)
    strokes(img, lines, core=1.0, width=0.75, halo=0.42, spread=2.8, window=ring_window(c, 123.0, 127.5))
    return img.save("sigil.png")


# Light shafts, 64 x 256, white (tinted, added; pulsing): several soft upright rays of different widths and strengths,
# a little life along them, fading in softly from the top and out to nothing at the bottom; nothing at the sides.
SHAFT_RAYS = ((13.0, 2.0, 0.42, 1.5), (21.0, 4.5, 0.62, -1.0), (30.0, 1.8, 0.85, 0.8), (37.5, 6.0, 0.5, -2.0),
              (46.0, 2.8, 0.66, 1.2), (52.5, 1.5, 0.38, -0.6))


def shaft():
    w, h = 64, 256
    img = white(w, h)
    life = Noise(9701, 16, 8)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            a = 0.0
            for k, (x0, sig, st, slant) in enumerate(SHAFT_RAYS):
                xc = x0 + slant * Y / h
                a += st * math.exp(-((X - xc) / sig) ** 2) * (0.8 + 0.2 * life.fbm(k * 2.0, Y / 32, 2))
            a *= smoothstep(0.0, 44.0, Y) * (1 - Y / h) ** 1.3
            a *= smoothstep(0.0, 6.0, min(X, w - X))
            img.a[y * w + x] = clamp(a)
    return img.save("shaft.png")


# A floating naaru crystal, 64 x 128, in its own colours: a long hexagonal crystal pointed both ends, pale teal to
# white, each facet lit from the top left, those turned away holding a gold reflection; a soft pale light round it.
def crystal():
    w, h = 64, 128
    img = Image(w, h)
    cx, cy = 32.0, 64.0
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            d = math.hypot((X - cx) / 1.0, (Y - cy) / 2.6)
            g = 0.22 * math.exp(-(d / 13.0) ** 2) * (1 - smoothstep(20.0, 24.0, d))
            if g > 0.003:
                img.over(y * w + x, NAARU, g)
    pts = bipyramid(cx, cy, 15.5, 58.0, 0.38, lean=0.6)
    sdf, box = convex_sdf(pts)
    shadow(img, box, lambda x, y: cover(sdf(x, y)), (1.2, 1.8), 1.2, 0.25, color=(0.02, 0.06, 0.08))
    crystal_shade(img, sdf, box, slope=1.0, gain=1.0, gold=0.5, spec=0.8, gloss=24, inner=0.12,
                  material=CRYSTAL_DEEP)
    # A finer inner facet line: an inset crystal, its edges a faint bright line.
    sdf2, _ = convex_sdf(bipyramid(cx + 0.3, cy, 6.0, 40.0, 0.3, lean=0.4))
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            if sdf(X, Y) > -1.5:
                continue
            e = math.exp(-(sdf2(X, Y) / 0.6) ** 2) * 0.22
            if e > 0.003:
                img.lighten(y * w + x, (1.0, 1.0, 1.0), e)
    glow_at(img, cx - 6.0, cy - 22.0, 1.6, 0.7, (1.0, 1.0, 1.0), cut=4.0)
    return img.save("crystal.png")


# The corner pieces, 64 x 64 each: a gold bracket for one corner of a small bag. Two faceted angular arms along its two
# edges (CORNER_E in), each ending in a point, a small crystalline tooth pointing in from each, a fine line inside them;
# a gold naaru star at the corner with a tiny crystal. Drawn in corner space (u, v from the corner along its edges,
# symmetrical about the diagonal) and evaluated where each corner's pixels land, so each is lit from the top left.
CORNER_E = 2.5
CORNER_STAR = 9.0


def corner_iron():
    iron = Iron()
    e = CORNER_E
    for horiz in (True, False):
        def P(u, v, horiz=horiz):
            return (u, v) if horiz else (v, u)

        iron.facets([P(e, e), P(56, e), P(49, e + 6.0), P(e + 6.0, e + 6.0)], bevel=0.5, top=0.35, z=0.4, ridge=0.42)
        iron.facets([P(33, e + 5.5), P(41, e + 5.5), P(37, e + 11.0)], bevel=0.4, top=0.3, z=0.35, ridge=0.42)
        iron.bar([P(15.5, e + 10.0), P(30.0, e + 10.0)], 0.6, 0.35, z=0.2)
    star = star_points(CORNER_STAR, CORNER_STAR, 9.5, 6.4, 2.6)
    iron.shape(lambda x, y: sd_poly(x, y, star), (0, 0, 20, 20), bevel=0.5, top=0.4, z=1.2, ridge=0.45)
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

        iron.draw(img, GOLD, shade=0.5, offset=(1.0, 1.4), blur=0.9, spec=0.6, mapping=mapping)
        gx = s - CORNER_STAR if fx else CORNER_STAR
        gy = s - CORNER_STAR if fy else CORNER_STAR
        glow_at(img, gx, gy, 2.0, 0.4, NAARU, cut=4.5)
        sdf, box = convex_sdf([(gx, gy - 2.6), (gx + 2.0, gy), (gx, gy + 2.6), (gx - 2.0, gy)])
        crystal_shade(img, sdf, box, slope=0.9, gold=0.2, inner=0.2)
        img.save(name)


# A star sparkle, 32 x 32, white (tinted, added): a soft bright core and four long fine points.
def mote():
    s = 32
    img = white(s, s)
    c = s / 2
    for y in range(s):
        for x in range(s):
            px, py = x + 0.5 - c, y + 0.5 - c
            r = math.hypot(px, py)
            a = math.exp(-(r / 1.8) ** 2) + 0.3 * math.exp(-(r / 4.5) ** 2)
            for ax, ay in ((1, 0), (0, 1)):
                along = abs(px * ax + py * ay)
                across = abs(-px * ay + py * ax)
                fall = clamp(1 - along / 13.0) ** 1.5
                a += 0.7 * math.exp(-(across / (0.35 + 0.55 * fall)) ** 2) * fall
            a *= 1 - smoothstep(12.5, 15.0, r)
            img.a[y * s + x] = clamp(a)
    return img.save("mote.png")


# --- Animation art --------------------------------------------------------------------------------------------------

# A column of holy light, 128 x 256, white (tinted, added): a bright core, soft falloff to nothing at the left and right
# edges, faint vertical streaks; its top quarter fading in from nothing at the very top (out of the sky), full at the
# bottom (v 1, where it lands).
def beam():
    w, h = 128, 256
    img = white(w, h)
    c = w / 2
    streaks = Noise(9801, 32, 4)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            dx = X - c
            prof = 0.35 * math.exp(-(dx / 2.6) ** 2) + 0.6 * math.exp(-(dx / 8.0) ** 2) + 0.4 * math.exp(-(dx / 24.0) ** 2)
            prof *= 1 + 0.2 * streaks.fbm(X / 4, Y / 64, 2)
            prof *= 1 - smoothstep(40.0, 63.0, abs(dx))
            prof *= smoothstep(0.0, 64.0, Y)
            img.a[y * w + x] = clamp(prof)
    return img.save("beam.png")


# A molten line, 128 x 16, white (tinted, added; stretched along the bag's edges): a bright thin core along the middle,
# a soft glow falling to nothing at the top and bottom rows, the same all along it but a touch dimmer at its two ends.
def trace():
    w, h = 128, 16
    img = white(w, h)
    cy = h / 2
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            dy = abs(Y - cy)
            a = 0.95 * math.exp(-(dy / 1.0) ** 2) + 0.35 * math.exp(-(dy / 3.2) ** 2)
            a *= 1 - smoothstep(5.0, 7.6, dy)
            a *= 0.8 + 0.2 * smoothstep(0.0, 8.0, min(X, w - X))
            img.a[y * w + x] = clamp(a)
    return img.save("trace.png")


# A plate's heat, 64 x 64, white (tinted, added; laid over a plate as it is stamped; tiles both ways): brightest along
# its top and bottom edges (the seams glowing), soft in the middle, faint rune lines across it.
def heat():
    s = 64
    img = white(s, s)
    lines = Lines(margin=6)
    for k, x0 in enumerate((16.0, 48.0)):
        for pl in glyph(k * 3 + 1, x0, 32.0, 5.0):
            lines.add_tiled(pl, s, s)
    lines.add_tiled([(-4, 23.0), (68, 23.0)], s)
    lines.add_tiled([(-4, 41.0), (68, 41.0)], s)
    lines.build(s, s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            e = min(Y, s - Y)
            a = 0.85 * math.exp(-(e / 4.0) ** 2) + 0.3 * math.exp(-(e / 12.0) ** 2) + 0.12
            d = lines.dist(X, Y)
            a += 0.22 * clamp(0.5 - (d - 0.5) / 0.9) + 0.06 * math.exp(-(d / 2.0) ** 2)
            img.a[y * s + x] = clamp(a)
    return img.save("heat.png")


# A pillar of light rising, 128 x 256, white (tinted, added): a bright core, soft edges to nothing at the sides, faint
# rising streaks; full at the bottom, fading toward the top (v 0) more gently than the beam.
def pillar():
    w, h = 128, 256
    img = white(w, h)
    c = w / 2
    streaks = Noise(9901, 32, 8)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            dx = X - c
            prof = 0.3 * math.exp(-(dx / 3.5) ** 2) + 0.55 * math.exp(-(dx / 11.0) ** 2) + 0.35 * math.exp(-(dx / 28.0) ** 2)
            prof *= 1 + 0.28 * streaks.fbm(X / 4, Y / 32, 2)
            prof *= 1 - smoothstep(42.0, 63.0, abs(dx))
            prof *= (Y / h) ** 0.55 * smoothstep(0.0, 10.0, Y)
            img.a[y * w + x] = clamp(prof)
    return img.save("pillar.png")


# --- Controls -------------------------------------------------------------------------------------------------------

def plate(name, field, outer, rim_w=1.6, enamel=True, rim_mat=None, top_col=(1.0, 0.95, 0.82), top_strength=0.45,
          inner_glow=0.0, flat=False, w=128, h=32):
    """A plate: a fine gold rim round a field (enamel or metal), lit from the top left, a thin highlight along its top
    edge. outer(x, y): the plate's signed distance (exact, so the rim's inside is outer + rim_w). flat: its look the
    same across x in its middle (a three-piece button)."""
    rim_mat = rim_mat or GOLD
    img = Image(w, h)
    cy = h / 2
    hh = h / 2 - 0.5

    def inner_d(x, y):
        return outer(x, y) + rim_w

    shadow(img, (0, 0, w, h), lambda x, y: cover(outer(x, y)), (0.6, 0.9), 0.6, 0.3)
    grain = Noise(9601, 32, 8)

    def field_fn(x, y):
        d = inner_d(x, y)
        hgt = (0.9 * math.sqrt(1 - (1 - clamp(-d / 4.0)) ** 2)) if enamel else 0.3 * clamp(-d / 2.0)
        return cover(d + 0.3), hgt, 0.0

    def tone(x, y):
        t = -0.13 * (y - cy) / hh
        if not enamel and not flat:
            t += 0.03 * grain.fbm(x / 6, y / 3, 2)
        return t

    relief(img, (0, 0, w, h), field_fn, field, depth=1.0, gain=1.0, spec=0.45 if enamel else 0.12,
           gloss=28 if enamel else 10, tone=tone)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            d = inner_d(X, Y)
            i = y * w + x
            if enamel and d < -1.0:
                g = 0.10 * math.exp(-((Y - (cy - hh * 0.42)) / 2.4) ** 2) * clamp(-d / 3.0)
                img.lighten(i, (1.0, 0.97, 0.88), g)
            if inner_glow and d < 0:
                img.lighten(i, (1.0, 0.82, 0.42), inner_glow * math.exp(-(-d / 2.6) ** 2))
            if 0 < -d < 2.5:
                topk = clamp(1 - (Y - (cy - hh + rim_w)) / 3.0)
                img.darken(i, 0.32 * (1 + d / 2.5) * (0.35 + 0.65 * topk))

    def rim(x, y):
        d = outer(x, y)
        c = cover(d) * clamp(0.5 + inner_d(x, y) + 0.2)
        return c, 0.9 * math.sin(clamp(-d / rim_w) * math.pi) ** 0.7, 0.0

    relief(img, (0, 0, w, h), rim, rim_mat, depth=1.1, gain=1.1, spec=0.45, gloss=24)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            d = -outer(X, Y)
            if d < 0:
                continue
            on_top = clamp(1 - (Y - (cy - hh)) / 2.2)
            g = top_strength * math.exp(-((d - 0.8) / 0.5) ** 2) * on_top
            if g > 0.003:
                img.lighten(y * w + x, top_col, g)
    return img


def tab_outer(x, y):
    # An angular draenic point on the left, running off the right edge (attached there); corners softened by 2.
    return sd_poly(x, y, [(4.5, 16.0), (15.0, 3.5), (150.0, 3.5), (150.0, 28.5), (15.0, 28.5)]) - 2.0


def tabs():
    img = plate("tab.png", BRONZE, tab_outer, rim_w=1.5, enamel=False, rim_mat=GOLD, top_strength=0.45)
    img.save("tab.png")
    img = plate("tab_selected.png", RICH, tab_outer, rim_w=1.5, enamel=True, rim_mat=GOLD, top_col=HOLY,
                top_strength=0.9, inner_glow=0.2)
    glow_at(img, 12.0, 16.0, 4.0, 0.25, NAARU, cut=8)
    sdf, box = convex_sdf([(12.0, 13.0), (14.2, 16.0), (12.0, 19.0), (9.8, 16.0)])
    crystal_shade(img, sdf, box, slope=0.9, gold=0.25, inner=0.2)
    img.save("tab_selected.png")


def button_outer(x, y):
    return sd_box(x, y, 64.0, 16.0, 63.6, 15.4, 5.0)


def buttons():
    plate("button.png", RICH, button_outer, rim_w=1.6, enamel=True, flat=True).save("button.png")
    plate("button_plain.png", BRONZE, button_outer, rim_w=1.6, enamel=False, flat=True).save("button_plain.png")
    plate("button_danger.png", DANGER, button_outer, rim_w=1.6, enamel=True, flat=True).save("button_danger.png")


FILES = {"body.png": (256, 256), "rail.png": (32, 256), "crown.png": (128, 32), "trim.png": (128, 16),
         "crest.png": (128, 128), "glow.png": (128, 128), "halo.png": (128, 128), "sigil.png": (256, 256),
         "shaft.png": (64, 256), "crystal.png": (64, 128), "corner_tl.png": (64, 64), "corner_tr.png": (64, 64),
         "corner_bl.png": (64, 64), "corner_br.png": (64, 64), "tab.png": (128, 32), "tab_selected.png": (128, 32),
         "button.png": (128, 32), "button_plain.png": (128, 32), "button_danger.png": (128, 32), "mote.png": (32, 32),
         "beam.png": (128, 256), "trace.png": (128, 16), "heat.png": (64, 64), "pillar.png": (128, 256)}


def check():
    ok = check_files()
    ok &= check_seam("body.png", across=False)
    ok &= check_seam("body.png", across=True)
    ok &= check_seam("rail.png", across=False)
    ok &= check_seam("crown.png", across=True)
    ok &= check_seam("trim.png", across=True)
    ok &= check_seam("heat.png", across=False)
    ok &= check_seam("heat.png", across=True)
    for name in ("crest.png", "glow.png", "halo.png", "sigil.png", "shaft.png", "crystal.png", "mote.png"):
        ok &= check_edges(name)
    ok &= check_edges("rail.png", ("top", "bottom"))
    ok &= check_edges("crown.png", ("left", "right", "top"))
    ok &= check_edges("trim.png", ("left", "right", "bottom"))
    ok &= check_edges("corner_tl.png", ("top", "left"))
    ok &= check_edges("corner_tr.png", ("top", "right"))
    ok &= check_edges("corner_bl.png", ("bottom", "left"))
    ok &= check_edges("corner_br.png", ("bottom", "right"))
    ok &= check_edges("beam.png", ("bottom",))
    ok &= check_edges("pillar.png", ("bottom",))
    ok &= check_edges("trace.png", ("left", "right"))
    for name in ("button.png", "button_plain.png", "button_danger.png"):
        ok &= check_middle(name, 12, 116)
    w, h, px = read_rgba("body.png")
    n = w * h
    mean = tuple(sum(p[c] for p in px) / n / 255 for c in range(3))
    lum = 0.3 * mean[0] + 0.59 * mean[1] + 0.11 * mean[2]
    good = lum < 0.15
    print("  body mean RGB (%.3f, %.3f, %.3f), luminance %.3f%s" % (mean + (lum, "" if good else "  <-- FAILS")))
    ok &= good
    for name in ("tab.png", "tab_selected.png", "button.png", "button_plain.png", "button_danger.png"):
        col, lum, cov = stats(name)
        good = lum < 0.35
        print("  plate %-17s mean (%.3f, %.3f, %.3f), luminance %.3f, coverage %.2f%s" % (
            name, col[0], col[1], col[2], lum, cov, "" if good else "  <-- FAILS"))
        ok &= good
    for name in ("glow.png", "halo.png", "sigil.png", "shaft.png", "mote.png", "beam.png", "trace.png", "heat.png",
                 "pillar.png", "crest.png", "crystal.png", "rail.png", "crown.png"):
        col, lum, cov = stats(name)
        print("  cover %-17s %.3f, mean (%.2f, %.2f, %.2f)" % (name, cov, col[0], col[1], col[2]))
    return ok


MAKERS = [body, rail, crown, trim, crest, glow, halo, sigil, shaft, crystal, corners, mote, tabs, buttons, beam, trace,
          heat, pillar]


def main():
    os.makedirs(OUT, exist_ok=True)
    only = set(sys.argv[1:])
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
