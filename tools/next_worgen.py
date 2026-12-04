#!/usr/bin/env python3
# Makes the Races - Worgen theme's art (a BetterBags Next theme): Gilneas City, Victorian gothic under a full moon:
# wrought iron, gaslamps, fog and rain. A near-black charcoal-green damask wallpaper for the body, faded and stained;
# a slim wrought-iron rail with S-scrolls and fleur-de-lis brackets down the inner side; a band of lancet arches with
# trefoils along the top and an iron fence with spear and fleur finials along the bottom; ground mist; the Gilnean crest
# (per warcraft.wiki.gg: a red circle bisected by a horizontal line with three upright lances, on a grey field) in an
# iron roundel scored by a claw; a gas lamp post; wrought-iron corner brackets drawn for each corner; the moon, a shaft
# of moonlight, fog puffs, a claw slash, a glowing eye, rain, a gaslight ember; iron tabs and enamel buttons.
# Everything is lit from the top left: iron is drawn as one height field of round bars and forged shapes, its coverage
# supersampled 4 x 4 at its edges, and shaded. Art in its own colours is drawn untinted; light and weather (glow, mist,
# beam, puff, claw, eye, rain, mote) are white, their shape in the alpha, so the theme tints them. Every random source is
# seeded: runs are byte-identical. Standard library only. Run from the addon's root:
#   python3 tools/next_worgen.py              (everything, then the checks)
#   python3 tools/next_worgen.py body crest   (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Worgen")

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


def sd_ellipse(x, y, cx, cy, rx, ry, ang=0.0):
    """Close to the distance from an ellipse turned ang degrees (clockwise); good enough for these shapes."""
    a = math.radians(ang)
    ca, sa = math.cos(a), math.sin(a)
    px, py = x - cx, y - cy
    u, v = px * ca + py * sa, -px * sa + py * ca
    k = math.hypot(u / rx, v / ry)
    return (k - 1) * min(rx, ry)


def lens_d(x, y, cx, cy, a, b):
    """A vesica (a pointed oval, the intersection of two circles): a half width a across, b half height."""
    R = (a * a + b * b) / (2 * a)
    return max(math.hypot(x - (cx + R - a), y - cy), math.hypot(x - (cx - R + a), y - cy)) - R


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
    place on the ramp), a highlight where it faces the half vector, cavities darkened."""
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
            col = (min(1, col[0] * k + s), min(1, col[1] * k + s * 1.04), min(1, col[2] * k + s * 1.1))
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


# --- Wrought iron ---------------------------------------------------------------------------------------------------
# One height field of round bars (polylines, their half width tapering along them, each a tube) and forged shapes (a
# signed distance, bevelled to a flat top) and domes (rivets, knobs), the union taking the highest. Prims are bucketed
# on an 8-pixel grid. A tiled piece adds copies shifted a period either way, so its edges meet exactly.

def bezier(p0, p1, p2, p3, n=24):
    pts = []
    for i in range(n + 1):
        t = i / n
        u = 1 - t
        pts.append((u * u * u * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t * t * t * p3[0],
                    u * u * u * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t * t * t * p3[1]))
    return pts


def spiral(cx, cy, r0, r1, a0, turns, cw=True):
    """A logarithmic spiral round (cx, cy) from radius r0 at a0 degrees (0 is right, clockwise on screen) to r1."""
    n = max(12, int(abs(turns) * TAU * max(r0, r1) / 0.7))
    sgn = 1 if cw else -1
    pts = []
    for i in range(n + 1):
        s = i / n
        a = math.radians(a0) + sgn * turns * TAU * s
        r = r0 * (r1 / r0) ** s
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def scroll_from(px, py, r0, r1, a0, turns, cw=True):
    """A spiral starting at (px, py): its centre r0 from it, the start a0 degrees round from the centre."""
    a = math.radians(a0)
    return spiral(px - r0 * math.cos(a), py - r0 * math.sin(a), r0, r1, a0, turns, cw)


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

    def coverage(self, x, y, d=None):
        """Coverage of the pixel centred at (x, y), supersampled 4 x 4 near an edge."""
        if d is None:
            d = self.field(x, y)[0]
        if d < -1.25:
            return 1.0
        if d > 1.25:
            return 0.0
        n = 0
        for j in range(4):
            for i in range(4):
                if self.field(x + (i + 0.5) / 4 - 0.5, y + (j + 0.5) / 4 - 0.5)[0] < 0:
                    n += 1
        return n / 16.0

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
            # Near an edge, coverage and height are both averaged over 4 x 4 samples: thin bars on a slant then
            # shade smoothly instead of in steps.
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


def fleur(iron, cx, cy, s, up=True, z=0.4):
    """A fleur-de-lis s tall, its band at (cx, cy), pointing up (or down)."""
    k = -1 if up else 1
    # The middle petal: a pointed lens rising from the band.
    iron.shape(lambda x, y: lens_d(x, y, cx, cy + k * 0.33 * s, 0.13 * s, 0.36 * s),
               (cx - 0.15 * s, cy - 0.75 * s, cx + 0.15 * s, cy + 0.75 * s), bevel=0.11 * s, top=0.12 * s, z=z,
               ridge=0.25)
    # The side petals: out and up, curling back down and in.
    for sx in (-1, 1):
        p0 = (cx + sx * 0.06 * s, cy + k * 0.04 * s)
        p1 = (cx + sx * 0.30 * s, cy + k * 0.10 * s)
        p2 = (cx + sx * 0.46 * s, cy + k * 0.38 * s)
        p3 = (cx + sx * 0.30 * s, cy + k * 0.44 * s)
        pts = bezier(p0, p1, p2, p3, 16)
        cxs, cys = cx + sx * 0.24 * s, cy + k * 0.33 * s
        a0 = math.degrees(math.atan2(p3[1] - cys, p3[0] - cxs))
        cw = (sx > 0) == (k > 0)
        pts += spiral(cxs, cys, math.hypot(p3[0] - cxs, p3[1] - cys), 0.035 * s, a0, 0.55, cw)[1:]
        iron.bar(pts, 0.075 * s, 0.035 * s, z=z * 0.8, knob=0.05 * s)
    # The band, and a short tail below it.
    iron.shape(lambda x, y: sd_box(x, y, cx, cy, 0.2 * s, 0.055 * s, 0.03 * s),
               (cx - 0.22 * s, cy - 0.08 * s, cx + 0.22 * s, cy + 0.08 * s), bevel=0.05 * s, top=0.07 * s, z=z + 0.6)
    iron.shape(lambda x, y: lens_d(x, y, cx, cy - k * 0.15 * s, 0.07 * s, 0.13 * s),
               (cx - 0.1 * s, cy - 0.3 * s, cx + 0.1 * s, cy + 0.3 * s), bevel=0.05 * s, top=0.07 * s, z=z * 0.6)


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


# --- Materials ------------------------------------------------------------------------------------------------------
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55.

BODY_MEAN = (0.075, 0.085, 0.08)
IRON = [(0.0, (0.035, 0.04, 0.045)), (0.3, (0.11, 0.12, 0.13)), (0.55, (0.22, 0.23, 0.25)), (0.8, (0.42, 0.44, 0.48)),
        (1.0, (0.80, 0.84, 0.92))]
SILVER = [(0.0, (0.10, 0.11, 0.13)), (0.3, (0.30, 0.32, 0.36)), (0.55, (0.52, 0.55, 0.60)), (0.8, (0.74, 0.78, 0.84)),
          (1.0, (0.95, 0.97, 1.0))]
FIELD = [(0.0, (0.20, 0.21, 0.22)), (0.3, (0.32, 0.33, 0.34)), (0.55, (0.44, 0.45, 0.46)), (0.8, (0.55, 0.56, 0.58)),
         (1.0, (0.72, 0.74, 0.77))]
RED = [(0.0, (0.22, 0.03, 0.03)), (0.3, (0.45, 0.08, 0.07)), (0.55, (0.70, 0.15, 0.13)), (0.8, (0.86, 0.32, 0.26)),
       (1.0, (1.0, 0.70, 0.62))]
WINE = [(0.0, (0.10, 0.015, 0.025)), (0.3, (0.22, 0.04, 0.05)), (0.55, (0.36, 0.07, 0.08)), (0.8, (0.54, 0.16, 0.15)),
        (1.0, (0.86, 0.50, 0.44))]
MOSS = [(0.0, (0.02, 0.05, 0.035)), (0.3, (0.05, 0.13, 0.09)), (0.55, (0.10, 0.24, 0.16)), (0.8, (0.22, 0.40, 0.28)),
        (1.0, (0.62, 0.78, 0.66))]
CHARCOAL = [(0.0, (0.03, 0.035, 0.035)), (0.3, (0.07, 0.08, 0.08)), (0.55, (0.12, 0.13, 0.13)),
            (0.8, (0.22, 0.24, 0.24)), (1.0, (0.55, 0.58, 0.60))]
GASLIGHT = (0.95, 0.72, 0.38)
GAS_HOT = (1.0, 0.93, 0.72)
MOON = (0.70, 0.78, 0.90)
SHADE = (0.01, 0.015, 0.015)


# --- Resting art ----------------------------------------------------------------------------------------------------

# The body, 256 x 256, opaque, tiled both ways: faded damask wallpaper, a charcoal-green ground with a symmetrical
# medallion (a half-drop: at (64, 64) and (192, 192)) and a small rosette between (at (192, 64) and (64, 192)), each a
# shade lighter, flocked; mottled, with faint water stains and their tide lines. Rescaled at the end to average
# BODY_MEAN, so light text reads on it.
def medallion_d(u, v):
    """The damask medallion's shapes round its middle (u = |x|, mirrored), a signed distance."""
    d = lens_d(u, v, 0, -4, 6.5, 24)                                    # the middle bud
    d = min(d, math.hypot(u, v + 34) - 3.6)                             # its pearl
    d = min(d, lens_d(u, v, 0, -44, 2.2, 6.0))                          # the top spike
    d = min(d, sd_ellipse(u, v, 15, -14, 4.6, 15, 28))                  # the upper leaves, leaning out
    d = min(d, sd_ellipse(u, v, 19, 16, 4.0, 14, -52))                  # the lower leaves, sweeping out
    d = min(d, abs(math.hypot(u - 30, v + 2) - 5.5) - 1.2)              # a curl either side
    d = min(d, lens_d(u, v, 0, 32, 3.6, 9.5))                           # the foot
    d = min(d, math.hypot(u - 9, v - 42) - 1.8)                         # pearls below
    d = min(d, math.hypot(u - 22, v + 34) - 1.6)
    ring = abs(sd_ellipse(u, v, 0, 0, 40, 54)) - 0.9                    # the cartouche round it
    return min(d, ring)


def rosette_d(u, v):
    d = math.hypot(u, v) - 3.0
    for a in range(4):
        ang = a * 90 + 45
        ca, sa = math.cos(math.radians(ang)), math.sin(math.radians(ang))
        pu, pv = u * ca + v * sa, -u * sa + v * ca
        d = min(d, lens_d(pv, pu, 0, 9, 3.2, 6.5))
    for a in range(4):
        ang = math.radians(a * 90)
        d = min(d, math.hypot(u - 15 * math.cos(ang), v - 15 * math.sin(ang)) - 1.4)
    return d


def body():
    s = 256
    img = Image(s, s, (0, 0, 0, 1))
    mott = Noise(4101, 8, 8)
    stain = Noise(4102, 4, 4)
    fade = Noise(4103, 8, 8)
    fine = Noise(4104, 64, 64)
    centres = [(64, 64, 0), (192, 192, 0), (192, 64, 1), (64, 192, 1)]
    vals = [0.0] * (s * s)
    green = [0.0] * (s * s)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            pat, edge = 0.0, 0.0
            for cx, cy, kind in centres:
                for ox in (-s, 0, s):
                    for oy in (-s, 0, s):
                        u, v = X - cx - ox, Y - cy - oy
                        if abs(u) > 44 or abs(v) > 58:
                            continue
                        d = medallion_d(abs(u), v) if kind == 0 else rosette_d(abs(u), v)
                        c = cover(d, 1.2)
                        if c > pat:
                            pat = c
                        # A fine darker line inside each shape's edge (the flock's raised rim).
                        edge = max(edge, math.exp(-((d + 1.3) / 0.6) ** 2) * (d < 0))
            vis = 0.55 + 0.45 * smoothstep(-0.5, 0.6, fade.fbm(X / 32, Y / 32, 2))
            m = 1.0 + 0.12 * mott.fbm(X / 32, Y / 32, 3) + 0.03 * fine.at(X / 4, Y / 4)
            m += (0.20 * pat - 0.06 * edge) * vis
            # Water stains: darker pools with a faint lighter tide line round them.
            st = stain.fbm(X / 64, Y / 64, 3)
            m -= 0.07 * smoothstep(0.18, 0.40, st)
            m += 0.035 * math.exp(-((st - 0.18) / 0.03) ** 2)
            i = y * s + x
            vals[i] = m
            green[i] = 0.5 + 0.5 * mott.at(X / 32 + 3, Y / 32 + 5)
    for i in range(s * s):
        m, g = vals[i], green[i]
        img.r[i] = BODY_MEAN[0] * m * (0.96 + 0.06 * (1 - g))
        img.g[i] = BODY_MEAN[1] * m * (0.98 + 0.04 * g)
        img.b[i] = BODY_MEAN[2] * m
    n = s * s
    mean = (sum(img.r) / n, sum(img.g) / n, sum(img.b) / n)
    k = [BODY_MEAN[c] / mean[c] for c in range(3)]
    img.r = [v * k[0] for v in img.r]
    img.g = [v * k[1] for v in img.g]
    img.b = [v * k[2] for v in img.b]
    print("  body mean RGB (%.4f, %.4f, %.4f), before rescale (%.4f, %.4f, %.4f)" % (
        sum(img.r) / n, sum(img.g) / n, sum(img.b) / n, mean[0], mean[1], mean[2]))
    return img.save("body.png")


# The rail, 32 x 256, repeating down the inner side: a slim round bar down the middle; a fleur-de-lis bracket (a collar
# on the bar with a fleur either side, pointing out) at 64 and 192; between them, at 0 and 128, a pair of S-scrolls
# off the bar, one curling out left and up, the other right and down. Clear beside it.
RAIL_W, RAIL_H, RAIL_HALF = 32, 256, 1.9
RAIL_BRACKETS = (64, 192)
RAIL_SCROLLS = (0, 128)


def rail():
    w, h = RAIL_W, RAIL_H
    img = Image(w, h)
    cx = w / 2
    iron = Iron()
    iron.bar([(cx, -4), (cx, h + 4)], RAIL_HALF, z=0.6)
    for cy in RAIL_BRACKETS:
        # A fleur above and below the collar, the bracket's arms reaching out either side as small C-scrolls.
        fleur(iron, cx, cy - 7, 13, up=True)
        fleur(iron, cx, cy + 7, 13, up=False)
        for sx in (-1, 1):
            pts = bezier((cx, cy - 2), (cx + sx * 5, cy - 3), (cx + sx * 10, cy - 1), (cx + sx * 10.5, cy + 3), 14)
            pts += scroll_from(cx + sx * 10.5, cy + 3, 3.0, 0.8, 0 if sx > 0 else 180, 0.85, cw=sx > 0)[1:]
            iron.bar(pts, 1.0, 0.55, z=0.2, knob=0.9)
        iron.shape(lambda x, y, cy=cy: sd_box(x, y, cx, cy, 3.6, 1.6, 0.8), (cx - 4, cy - 2, cx + 4, cy + 2),
                   bevel=1.0, top=1.2, z=1.6)
    for cy in RAIL_SCROLLS:
        for sx, sy in ((-1, -1), (1, 1)):
            # From the bar, out and on to a curl.
            ax, ay = cx + sx * 1.0, cy - sy * 14
            pts = bezier((ax, ay), (cx + sx * 9, cy - sy * 13), (cx + sx * 11, cy - sy * 4), (cx + sx * 8, cy + sy * 1), 18)
            cxs, cys = cx + sx * 6.2, cy - sy * 2.6
            a0 = math.degrees(math.atan2(pts[-1][1] - cys, pts[-1][0] - cxs))
            pts += spiral(cxs, cys, math.hypot(pts[-1][0] - cxs, pts[-1][1] - cys), 0.9, a0, 0.9, cw=(sx * sy) > 0)[1:]
            iron.bar(pts, 1.05, 0.55, z=0.2, knob=0.95)
            # The other half of the S: back to the bar the other way, curling small.
            pts = bezier((cx + sx * 1.0, cy + sy * 10), (cx + sx * 5, cy + sy * 10), (cx + sx * 7, cy + sy * 6),
                         (cx + sx * 5.5, cy + sy * 3.5), 12)
            iron.bar(pts, 0.85, 0.5, z=0.15, knob=0.8)
        iron.shape(lambda x, y, cy=cy: sd_box(x, y, cx, cy - 14, 3.0, 1.2, 0.6), (cx - 4, cy - 16, cx + 4, cy - 12),
                   bevel=0.8, top=1.0, z=1.5)
        iron.shape(lambda x, y, cy=cy: sd_box(x, y, cx, cy + 14, 3.0, 1.2, 0.6), (cx - 4, cy + 12, cx + 4, cy + 16),
                   bevel=0.8, top=1.0, z=1.5)
    iron.tile(py=h)
    iron.build(w, h)
    iron.draw(img, shade=0.55, offset=(1.2, 1.6), blur=1.1)
    return img.save("rail.png")


# The arch along the top, 128 x 32, repeating along: a thin iron bar along the top (ARCH_TOP), short pendant posts at
# every 64 (0, 64) hanging to a drop finial, and between them a pointed (lancet) arch, two lines, its apex just under
# the bar, a small trefoil under each apex. Clear below.
ARCH_TOP = 3.0
ARCH_SPRING, ARCH_APEX = 23.5, 7.0


def lancet(x, cx, half, spring, apex):
    """The y of a pointed arch over x: two circular arcs meeting at the apex, each centred across the middle and below
    the springing (so a low arch still comes to a point)."""
    rise = spring - apex
    c = 0.5 * half
    d = ((half + c) ** 2 - c * c - rise * rise) / (2 * rise)
    R = math.hypot(half + c, d)
    u = min(abs(x - cx), half)
    return spring + d - math.sqrt(max(0.0, R * R - (u + c) ** 2))


def arch():
    w, h = 128, 32
    img = Image(w, h)
    iron = Iron()
    iron.bar([(-8, ARCH_TOP), (w + 8, ARCH_TOP)], 1.35, z=0.8)
    iron.bar([(-8, ARCH_TOP + 3.2), (w + 8, ARCH_TOP + 3.2)], 0.5, z=0.1)
    for px in (0, 64):
        iron.bar([(px, ARCH_TOP), (px, ARCH_SPRING + 1)], 1.1, 0.95, z=0.6)
        iron.shape(lambda x, y, px=px: lens_d(x, y, px, ARCH_SPRING + 2.4, 1.6, 3.2),
                   (px - 2, ARCH_SPRING - 1, px + 2, ARCH_SPRING + 6), bevel=1.0, top=1.4, z=0.6, ridge=0.2)
        iron.dome(px, ARCH_SPRING - 0.5, 1.6, 0.9)
    for ax in (32, 96):
        outer = [(ax + u * 0.5, lancet(ax + u * 0.5, ax, 32, ARCH_SPRING, ARCH_APEX)) for u in range(-64, 65)]
        inner = [(ax + u * 0.5, lancet(ax + u * 0.5, ax, 28.0, ARCH_SPRING + 0.5, ARCH_APEX + 4.5)) for u in range(-56, 57)]
        iron.bar(outer, 1.05, z=0.4)
        iron.bar(inner, 0.75, z=0.2)
        # A trefoil under the apex: three rings round a point, on a short stem from the inner arch.
        tx, ty = ax, ARCH_APEX + 11.0
        for k in range(3):
            a = math.radians(-90 + 120 * k)
            rx, ry = tx + 2.9 * math.cos(a), ty + 2.9 * math.sin(a)
            iron.bar(spiral(rx, ry, 2.2, 2.2, 0, 1.0), 0.6, z=0.3)
        iron.dome(tx, ty, 1.0, 0.4)
        # A small curl in each spandrel, hanging from the top bar.
        for sx in (-1, 1):
            pts = bezier((ax + sx * 22, ARCH_TOP + 1), (ax + sx * 22, ARCH_TOP + 4), (ax + sx * 25, ARCH_TOP + 6),
                         (ax + sx * 27, ARCH_TOP + 5), 10)
            cxs, cys = ax + sx * 26.5, ARCH_TOP + 3.6
            a0 = math.degrees(math.atan2(pts[-1][1] - cys, pts[-1][0] - cxs))
            pts += spiral(cxs, cys, math.hypot(pts[-1][0] - cxs, pts[-1][1] - cys), 0.6, a0, 0.75, cw=sx < 0)[1:]
            iron.bar(pts, 0.65, 0.4, z=0.1, knob=0.6)
    iron.tile(px=w)
    iron.build(w, h)
    iron.draw(img, shade=0.5, offset=(0.9, 1.4), blur=1.0)
    return img.save("arch.png")


# The fence along the bottom, 128 x 32, repeating along: a rail near the bottom (FENCE_LOW) and a slimmer one higher
# (FENCE_HIGH), pickets every 16 (at 8, 24, ...) rising to finials, spears and fleurs in turn, a ring between each pair
# of pickets between the rails. Open at the bottom.
FENCE_LOW, FENCE_HIGH = 27.0, 15.0


def fence():
    w, h = 128, 32
    img = Image(w, h)
    iron = Iron()
    iron.bar([(-8, FENCE_LOW), (w + 8, FENCE_LOW)], 1.5, z=0.8)
    iron.bar([(-8, FENCE_HIGH), (w + 8, FENCE_HIGH)], 1.1, z=0.7)
    for k in range(8):
        px = 8 + 16 * k
        iron.bar([(px, h + 4), (px, 11.0)], 0.95, z=0.4)
        if k % 2 == 0:
            iron.shape(lambda x, y, px=px: lens_d(x, y, px, 8.0, 2.2, 5.0), (px - 3, 2, px + 3, 14), bevel=1.0, top=1.2,
                       z=0.4, ridge=0.25)
            iron.shape(lambda x, y, px=px: sd_box(x, y, px, 12.4, 2.0, 0.8, 0.4), (px - 3, 11, px + 3, 14), bevel=0.6,
                       top=0.8, z=0.8)
        else:
            fleur(iron, px, 11.5, 12, up=True, z=0.3)
        # Collars where the picket crosses each rail.
        for ry in (FENCE_LOW, FENCE_HIGH):
            iron.shape(lambda x, y, px=px, ry=ry: sd_box(x, y, px, ry, 1.6, 2.4, 0.7), (px - 2, ry - 3, px + 2, ry + 3),
                       bevel=0.8, top=1.0, z=1.3)
    for k in range(8):
        rx = 16 * k
        ry = (FENCE_LOW + FENCE_HIGH) / 2
        iron.bar(spiral(rx, ry, 4.4, 4.4, 0, 1.0), 0.6, z=0.2)
        iron.dome(rx, ry, 1.0, 0.2)
    iron.tile(px=w)
    iron.build(w, h)
    iron.draw(img, shade=0.5, offset=(0.9, 1.4), blur=1.0)
    return img.save("fence.png")


# Ground mist, 256 x 64, white, repeating along: dense at the bottom, thinning to nothing at the top, in drifting
# wisps (warped fbm that repeats across exactly every 256).
def mist():
    w, h = 256, 64
    img = white(w, h)
    n1 = Noise(4601, 8, 64)
    n2 = Noise(4602, 16, 64)
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            q = n2.fbm(X / 16, Y / 16, 2)
            wisp = n1.fbm(X / 32 + 0.0, Y / 10 + q * 0.6, 4)
            t = Y / h
            base = smoothstep(0.0, 1.0, t) ** 1.6
            a = base * (0.62 + 0.55 * wisp) + 0.25 * smoothstep(0.55, 1.0, t)
            a *= smoothstep(0.0, 0.25, t)
            v = 0.86 + 0.1 * wisp
            i = y * w + x
            img.r[i] = img.g[i] = img.b[i] = clamp(v)
            img.a[i] = clamp(a * 0.9)
    return img.save("mist.png")


# The crest, 128 x 128: an iron roundel (CREST_R, its rim CREST_RIM wide, a bead inside it, eight rivets round it), a grey
# field inside, the Gilnean emblem in red enamel on it (a ring, a horizontal bar through it, three upright lances), and
# three thin claw scratches across the field, from top right to bottom left. Nothing reaches its edges.
CREST_C = 64.0
CREST_R, CREST_RIM = 59.0, 6.5


def emblem_d(x, y):
    cx = cy = CREST_C
    d = abs(math.hypot(x - cx, y - cy) - 22.0) - 2.6
    d = min(d, sd_box(x, y, cx, cy, 30.0, 1.9, 0.6))
    for lx, top, bot in ((cx - 12, 30.0, 30.0), (cx, 36.0, 34.0), (cx + 12, 30.0, 30.0)):
        hw = 1.9 if lx == cx else 1.6
        d = min(d, sd_box(x, y, lx, cy + (bot - top) / 2, hw, (top + bot) / 2, 0.4))
        # The lance's head: a long point above, a small cross-guard under it.
        d = min(d, lens_d(x, y, lx, cy - top - 5.0, 3.0 if lx == cx else 2.6, 7.5 if lx == cx else 6.5))
        d = min(d, sd_box(x, y, lx, cy - top + 1.0, 3.2, 0.9, 0.4))
        # A ferrule at its foot.
        d = min(d, sd_box(x, y, lx, cy + bot, 2.6, 1.3, 0.5))
    return d


def crest():
    s = 128
    img = Image(s, s)
    c = CREST_C
    grain = Noise(4701, 16, 16)
    fieldR = CREST_R - CREST_RIM

    def disc(x, y):
        return math.hypot(x - c, y - c) - CREST_R

    shadow(img, (0, 0, s, s), lambda x, y: cover(disc(x, y)), (1.6, 2.2), 1.6, 0.55)

    def field(x, y):
        r = math.hypot(x - c, y - c)
        return cover(r - fieldR - 0.5), 0.2 * math.sqrt(max(0.0, 1 - (r / (fieldR + 4)) ** 2)) * 20, 0.0

    relief(img, (0, 0, s, s), field, FIELD, depth=0.1, gain=1.0, spec=0.18, gloss=10,
           tone=lambda x, y: 0.035 * grain.fbm(x / 3, y / 12, 2) - 0.05)
    # The emblem's shadow on the field, then the emblem in red enamel.
    shadow(img, (20, 18, 108, 110), lambda x, y: cover(emblem_d(x, y)), (1.0, 1.4), 1.0, 0.5, clip=True)

    def emb(x, y):
        d = emblem_d(x, y)
        return cover(d), 1.3 * math.sqrt(1 - (1 - clamp(-d / 1.3)) ** 2), 0.0

    relief(img, (20, 18, 108, 110), emb, RED, depth=1.0, gain=1.15, spec=0.55, gloss=26)
    # Three claw scratches across the field: grooves, dark on their upper-left wall, lit on the lower-right.
    ux, uy = -0.62, 0.78
    ul = math.hypot(ux, uy)
    ux, uy = ux / ul, uy / ul
    nx, ny = -uy, ux                 # across: toward the bottom right
    if nx * 1 + ny * 1 < 0:
        nx, ny = -nx, -ny
    for k, off in enumerate((-8.0, 0.0, 8.0)):
        sx, sy = c + 22 + off * nx, c - 30 + off * ny
        L = 66.0 - abs(off) * 1.4
        for y in range(s):
            for x in range(s):
                X, Y = x + 0.5, y + 0.5
                if math.hypot(X - c, Y - c) > fieldR - 1:
                    continue
                px, py = X - sx, Y - sy
                along = px * ux + py * uy
                if along < -1 or along > L + 1:
                    continue
                t = clamp(along / L)
                # A slight curve, widest a third along.
                across = px * nx + py * ny - 2.5 * math.sin(math.pi * t)
                wd = 0.85 * math.sin(math.pi * t ** 0.8) + 0.05
                i = y * s + x
                img.darken(i, 0.75 * math.exp(-((across + 0.25) / (0.45 * wd + 0.2)) ** 2) * wd)
                img.lighten(i, (0.85, 0.87, 0.9), 0.45 * math.exp(-((across - 0.9) / 0.4) ** 2) * wd)
    # The rim: a raised iron ring, a fine bead inside it.

    def rim(x, y):
        r = math.hypot(x - c, y - c)
        a = CREST_R - r
        if a < -0.6 or a > CREST_RIM + 0.6:
            return 0.0, 0.0, 0.0
        hh = 1.6 * math.sin(clamp(a / CREST_RIM) * math.pi) ** 0.6
        bead = abs(a - (CREST_RIM - 1.0))
        hh = max(hh, 1.0 * math.sqrt(max(0.0, 1 - (bead / 1.0) ** 2)))
        groove = math.exp(-((a - (CREST_RIM - 2.2)) / 0.4) ** 2)
        return cover(-a) * cover(a - CREST_RIM - 0.2), hh, 0.5 * groove

    relief(img, (0, 0, s, s), rim, IRON, depth=1.6, gain=1.2, spec=0.6, gloss=22,
           tone=lambda x, y: 0.03 * grain.fbm(x / 4, y / 4, 2) + 0.03)
    iron = Iron()
    for k in range(8):
        a = math.radians(22.5 + 45 * k)
        iron.dome(c + (CREST_R - 3.2) * math.cos(a), c + (CREST_R - 3.2) * math.sin(a), 2.0, 1.4)
    iron.build(s, s)
    iron.draw(img, SILVER, shade=0.45, offset=(0.6, 0.9), blur=0.6)
    return img.save("crest.png")


# A soft round glow, 128 x 128, white. It fades to nothing before its edges.
def glow():
    s = 128
    img = white(s, s)
    c = s / 2
    for y in range(s):
        for x in range(s):
            r = math.hypot(x + 0.5 - c, y + 0.5 - c) / c
            a = (math.exp(-(r / 0.42) ** 2) * 0.85 + 0.15 * math.exp(-(r / 0.16) ** 2)) * (1 - smoothstep(0.8, 0.98, r))
            img.a[y * s + x] = clamp(a)
    return img.save("glow.png")


# The lamp post, 64 x 256: a fluted plinth standing on the bottom (from LAMP_BASE), a slim post, a collar part way, a
# ladder bar under the lantern with curled ends, the lantern (LAMP_TOP to LAMP_BOT): a bowl, a frame of four panes (two
# seen, either side of a mullion) glowing gaslight amber, flaring wider to the top; a pyramid cap and a ball finial.
LAMP_X = 32.0
LAMP_TOP, LAMP_BOT = 34.0, 68.0
LAMP_BASE = 254.0


def lamp_hw(y):
    """The lantern's half width at y (its panes), wider at the top."""
    return lerp(12.0, 8.5, clamp((y - LAMP_TOP) / (LAMP_BOT - LAMP_TOP)))


def lamppost():
    w, h = 64, 256
    img = Image(w, h)
    cx = LAMP_X
    # The lantern's light round it.
    glow_at(img, cx, 47, 13.0, 0.42, GASLIGHT, cut=29)
    iron = Iron()
    # The plinth: three steps, fluted.
    for y0, y1, hw in ((LAMP_BASE - 6, LAMP_BASE, 11.5), (LAMP_BASE - 30, LAMP_BASE - 6, 8.0),
                       (LAMP_BASE - 36, LAMP_BASE - 30, 6.2)):
        iron.shape(lambda x, y, y0=y0, y1=y1, hw=hw: sd_box(x, y, cx, (y0 + y1) / 2, hw, (y1 - y0) / 2, 1.2),
                   (cx - hw, y0, cx + hw, y1), bevel=2.0, top=2.0, z=0.5)
    for fx in (-5.0, -2.5, 0.0, 2.5, 5.0):
        iron.bar([(cx + fx, LAMP_BASE - 28), (cx + fx, LAMP_BASE - 8)], 0.85, z=1.6)
    # A tapered neck from the plinth to the post.
    iron.shape(lambda x, y: sd_poly(x, y, [(cx - 5.0, LAMP_BASE - 35), (cx + 5.0, LAMP_BASE - 35), (cx + 2.4, LAMP_BASE - 58),
                                          (cx - 2.4, LAMP_BASE - 58)]),
               (cx - 6, LAMP_BASE - 60, cx + 6, LAMP_BASE - 34), bevel=2.0, top=2.2, z=0.4)
    # The post.
    iron.bar([(cx, LAMP_BASE - 56), (cx, LAMP_BOT + 10)], 2.2, 1.9, z=0.5)
    for cy, hw in ((150.0, 3.4), (LAMP_BASE - 58, 3.6), (LAMP_BOT + 16, 3.0)):
        iron.shape(lambda x, y, cy=cy, hw=hw: sd_box(x, y, cx, cy, hw, 1.5, 0.8), (cx - hw, cy - 2, cx + hw, cy + 2),
                   bevel=1.0, top=1.2, z=2.0)
    # The ladder bar, curling down at its ends, and a pair of scrolls under it.
    ly = LAMP_BOT + 22
    iron.bar([(cx - 13, ly), (cx + 13, ly)], 1.2, z=1.0)
    for sx in (-1, 1):
        iron.bar(scroll_from(cx + sx * 13, ly, 2.6, 0.8, -90, 0.85, cw=sx > 0), 1.1, 0.6, z=1.0, knob=0.9)
        pts = bezier((cx + sx * 1.5, ly + 14), (cx + sx * 4, ly + 6), (cx + sx * 10, ly + 6), (cx + sx * 10, ly + 2), 14)
        iron.bar(pts, 0.8, 0.55, z=0.6)
    # The bowl under the lantern.
    iron.shape(lambda x, y: sd_poly(x, y, [(cx - 9.5, LAMP_BOT - 1), (cx + 9.5, LAMP_BOT - 1), (cx + 3.0, LAMP_BOT + 8),
                                          (cx - 3.0, LAMP_BOT + 8)]),
               (cx - 10, LAMP_BOT - 2, cx + 10, LAMP_BOT + 9), bevel=1.6, top=1.8, z=0.6)
    iron.dome(cx, LAMP_BOT + 9.5, 2.2, 0.5)
    # The lantern's frame: its sides, a mullion, rails top and bottom.
    for sx in (-1, 1):
        iron.bar([(cx + sx * lamp_hw(LAMP_TOP), LAMP_TOP), (cx + sx * lamp_hw(LAMP_BOT), LAMP_BOT)], 1.25, z=0.8)
    iron.bar([(cx, LAMP_TOP), (cx, LAMP_BOT)], 0.75, z=0.6)
    iron.bar([(cx - lamp_hw(LAMP_BOT) - 0.5, LAMP_BOT), (cx + lamp_hw(LAMP_BOT) + 0.5, LAMP_BOT)], 1.2, z=0.9)
    iron.bar([(cx - lamp_hw(LAMP_TOP) - 1.5, LAMP_TOP), (cx + lamp_hw(LAMP_TOP) + 1.5, LAMP_TOP)], 1.3, z=0.9)
    # The cap: a pyramid roof with flared eaves, a neck, a ball and a spike.
    iron.shape(lambda x, y: sd_poly(x, y, [(cx - 16.0, LAMP_TOP - 1.0), (cx + 16.0, LAMP_TOP - 1.0), (cx + 2.2, LAMP_TOP - 15.0),
                                          (cx - 2.2, LAMP_TOP - 15.0)]),
               (cx - 17, LAMP_TOP - 16, cx + 17, LAMP_TOP), bevel=2.5, top=2.0, z=0.6, ridge=0.08)
    iron.dome(cx, LAMP_TOP - 17.5, 3.0, 0.8)
    iron.shape(lambda x, y: lens_d(x, y, cx, LAMP_TOP - 24.5, 1.4, 5.0), (cx - 2, LAMP_TOP - 30, cx + 2, LAMP_TOP - 19),
               bevel=0.8, top=1.0, z=0.6)
    for sx in (-1, 1):
        iron.bar(scroll_from(cx + sx * 16.5, LAMP_TOP - 1.0, 1.8, 0.6, 90, 0.8, cw=sx < 0), 0.8, 0.5, z=0.5)
    iron.build(w, h)

    # The panes: gaslight, brightest low in the middle (the mantle), behind the frame.
    def pane(x, y):
        hw = lamp_hw(y)
        return clamp(hw - abs(x - cx) + 0.5) * clamp(y - LAMP_TOP + 0.5) * clamp(LAMP_BOT - y + 0.5)

    for y in range(int(LAMP_TOP) - 1, int(LAMP_BOT) + 2):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            c = pane(X, Y)
            if c <= 0:
                continue
            hot = math.exp(-(((X - cx) / 6.0) ** 2 + ((Y - 50) / 9.0) ** 2))
            col = mix(mix((0.62, 0.36, 0.12), GASLIGHT, 0.4 + 0.6 * clamp((Y - LAMP_TOP) / 22)), GAS_HOT, hot)
            # Faint reflections on the glass: a light streak toward the top left of each pane.
            q = abs((X - cx) + (Y - LAMP_TOP) * 0.12 + (lamp_hw(Y) * 0.55 if X < cx else -lamp_hw(Y) * 0.45))
            col = mix(col, (1.0, 0.97, 0.88), 0.25 * math.exp(-(q / 0.9) ** 2) * clamp(1 - (Y - LAMP_TOP) / 30))
            img.over(y * w + x, col, c)
    iron.draw(img, shade=0.55, offset=(1.2, 1.8), blur=1.2)
    # The light catching the iron round the panes, and a hot mantle.
    glow_at(img, cx, 50, 3.0, 0.75, GAS_HOT, cut=7)
    for y in range(int(LAMP_TOP) - 4, int(LAMP_BOT) + 4):
        for x in range(w):
            i = y * w + x
            if img.a[i] < 0.5:
                continue
            g = math.exp(-((x + 0.5 - cx) / 14.0) ** 2 - ((y + 0.5 - 47) / 20.0) ** 2)
            img.lighten(i, GASLIGHT, 0.18 * g)
    return img.save("lamppost.png")


# The corner brackets, 64 x 64 each: a wrought-iron bracket for one corner, two arms along its two edges meeting there,
# a diagonal stem with a pair of volutes, a C-scroll off each arm and a boss in the corner. Drawn in corner space (u, v
# from the corner along its two edges, symmetrical about the diagonal) and evaluated where each corner's pixels land, so
# every one is shaded with the light from the top left.
CORNER_EDGE = 3.2


def corner_iron():
    iron = Iron()
    e = CORNER_EDGE
    for horiz in (True, False):
        def P(u, v, horiz=horiz):
            return (u, v) if horiz else (v, u)
        # The arm, tapering to a curl at its end.
        arm = [P(e - 1, e), P(50, e)]
        arm += [P(*q) for q in [(50 + 6 * math.sin(a / 20 * math.pi * 0.5), e + 3.5 * (1 - math.cos(a / 20 * math.pi * 0.5)))
                                for a in range(1, 21)]]
        iron.bar(arm, 1.6, 1.0, z=0.6)
        sp = spiral(53.2, e + 6.2, 3.0, 0.8, -30, 0.9, cw=True)
        iron.bar([P(*q) for q in sp], 1.0, 0.55, z=0.5, knob=0.9)
        # A C-scroll hanging off the arm.
        pts = bezier((30, e), (30, e + 6), (36, e + 10), (40, e + 8), 14)
        cxs, cys = 38.0, e + 5.0
        a0 = math.degrees(math.atan2(pts[-1][1] - cys, pts[-1][0] - cxs))
        pts += spiral(cxs, cys, math.hypot(pts[-1][0] - cxs, pts[-1][1] - cys), 0.8, a0, 0.85, cw=False)[1:]
        iron.bar([P(*q) for q in pts], 0.95, 0.55, z=0.3, knob=0.85)
        # A small leaf of the second volute pair, between the stem and the arm.
        pts = bezier((13, e), (14, e + 4), (17, e + 6.5), (20.5, e + 6.0), 10)
        cxs, cys = 19.6, e + 3.6
        a0 = math.degrees(math.atan2(pts[-1][1] - cys, pts[-1][0] - cxs))
        pts += spiral(cxs, cys, math.hypot(pts[-1][0] - cxs, pts[-1][1] - cys), 0.7, a0, 0.8, cw=False)[1:]
        iron.bar([P(*q) for q in pts], 0.8, 0.45, z=0.2, knob=0.7)
        # The volute off the stem, curling toward this arm.
        pts = bezier((19, 19), (22, 14), (28, 12), (31, 15), 14)
        cxs, cys = 27.5, 16.5
        a0 = math.degrees(math.atan2(pts[-1][1] - cys, pts[-1][0] - cxs))
        pts += spiral(cxs, cys, math.hypot(pts[-1][0] - cxs, pts[-1][1] - cys), 0.9, a0, 1.0, cw=True)[1:]
        iron.bar([P(*q) for q in pts], 1.1, 0.55, z=0.35, knob=0.95)
    # The diagonal stem and its tip: a little spear past the volutes.
    iron.bar([(e + 1, e + 1), (21, 21)], 1.5, 1.2, z=0.5)
    iron.shape(lambda x, y: lens_d((x - y) / math.sqrt(2), (x + y) / math.sqrt(2), 0, 31.0, 1.8, 5.0),
               (16, 16, 30, 30), bevel=0.9, top=1.1, z=0.5, ridge=0.2)
    iron.shape(lambda x, y: sd_box((x - y) / math.sqrt(2), (x + y) / math.sqrt(2), 0, 26.0, 2.4, 0.8, 0.4),
               (15, 15, 23, 23), bevel=0.6, top=0.8, z=1.2)
    # The boss at the corner: a square plate, a rivet on it.
    iron.shape(lambda x, y: sd_box(x, y, e, e, 4.2, 4.2, 1.2), (e - 5, e - 5, e + 5, e + 5), bevel=1.2, top=1.4, z=1.0)
    iron.dome(e, e, 2.0, 1.6)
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

        iron.draw(img, shade=0.55, offset=(1.0, 1.5), blur=1.0, mapping=mapping)
        img.save(name)


# The moon, 256 x 256: a full moon MOON_R across its middle, pale silver-blue-white, a little brighter to the top left,
# its maria darker and bluer, a few faint craters (each lit on its lower right wall, shaded on its upper left), its limb
# a little darker; a soft halo round it fading to nothing at the edge.
MOON_R = 77.0


def moon():
    s = 256
    img = Image(s, s)
    c = s / 2
    mar = Noise(4901, 8, 8)
    fine = Noise(4902, 32, 32)
    rng = random.Random(4903)
    craters = []
    for _ in range(22):
        a = rng.uniform(0, TAU)
        r = MOON_R * math.sqrt(rng.uniform(0, 0.85))
        craters.append((c + r * math.cos(a), c + r * math.sin(a), rng.uniform(1.8, 6.5)))
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            r = math.hypot(X - c, Y - c)
            if r > MOON_R + 1:
                a = 0.5 * math.exp(-((r - MOON_R) / 16.0) ** 2) + 0.22 * math.exp(-((r - MOON_R) / 38.0) ** 2)
                a *= 1 - smoothstep(c - 26, c - 1, r)
                img.over(y * s + x, MOON, clamp(a))
                continue
            u, v = (X - c) / MOON_R, (Y - c) / MOON_R
            z = math.sqrt(max(0.0, 1 - u * u - v * v))
            b = 0.84 + 0.10 * z ** 0.5 - 0.05 * (u + v) * 0.5
            m = smoothstep(0.0, 0.45, mar.fbm(X / 24 + 0.5 * fine.fbm(X / 16, Y / 16, 2), Y / 24, 4))
            b -= 0.10 * m
            b += 0.025 * fine.fbm(X / 4, Y / 4, 2)
            for kx, ky, kr in craters:
                dx, dy = X - kx, Y - ky
                dd = math.hypot(dx, dy)
                if dd > kr + 1.5:
                    continue
                q = dd / kr
                if q < 1:
                    # Inside: the wall facing the light is the far (lower right) one.
                    side = (dx * 0.7 + dy * 0.7) / kr
                    b += 0.07 * side * q
                    b -= 0.035
                rim = math.exp(-((dd - kr) / 0.8) ** 2)
                b += 0.06 * rim * (0.5 - 0.5 * (dx + dy) / max(dd, 0.1) * 0.7)
            col = mix((0.70, 0.76, 0.86), (0.93, 0.95, 1.0), clamp(b))
            col = mix(col, (0.66, 0.72, 0.84), 0.22 * m)
            cv = cover(r - MOON_R)
            if cv < 1:
                a = 0.5 * math.exp(-((r - MOON_R) / 16.0) ** 2) + 0.22 * math.exp(-((r - MOON_R) / 38.0) ** 2)
                img.over(y * s + x, MOON, clamp(a))
            img.over(y * s + x, col, cv)
    return img.save("moon.png")


# A shaft of moonlight, 64 x 256, white: brightest at the top middle, widening a little and fading along its length,
# soft to both sides, nothing at the sides or the bottom.
def beam():
    w, h = 64, 256
    img = white(w, h)
    cx = w / 2
    for y in range(h):
        t = (y + 0.5) / h
        sig = 9.0 + 7.0 * t
        along = (1 - t) ** 1.4 * (1 - smoothstep(0.85, 1.0, t))
        for x in range(w):
            dx = x + 0.5 - cx
            a = (0.75 * math.exp(-(dx / sig) ** 2) + 0.25 * math.exp(-(dx / (sig * 0.35)) ** 2)) * along
            a *= 1 - smoothstep(cx - 8, cx - 0.5, abs(dx))
            img.a[y * w + x] = clamp(a)
    return img.save("beam.png")


# A fog puff, 256 x 256, white (very light greys): a dense soft billow, a few overlapping round lobes joined smoothly
# (PUFF_LOBES: centre and radius), its outline a little lumpy; alpha PUFF_ALPHA through the middle easing to nothing over
# PUFF_SOFT at the rim, the rim a few pixels inside the edges; only gentle low-contrast noise inside; lit from the top
# left, a faint darker underside. Thirty overlapping make a fog bank.
PUFF_LOBES = ((128, 128, 82), (72, 142, 60), (184, 140, 60), (108, 82, 56), (160, 86, 52), (128, 182, 62))
PUFF_ALPHA, PUFF_SOFT = 0.9, 62.0


def puff():
    s = 256
    img = white(s, s)
    c = s / 2
    lump = Noise(5101, 8, 8)
    soft = Noise(5102, 16, 16)
    k = 22.0
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            # The lobes' smooth union (an exponential soft minimum), the outline pushed in and out a little.
            e = sum(math.exp(-(math.hypot(X - lx, Y - ly) - lr) / k) for lx, ly, lr in PUFF_LOBES)
            d = -k * math.log(e) + 7.0 * lump.fbm(X / 32, Y / 32, 2)
            a = PUFF_ALPHA * smoothstep(0.0, PUFF_SOFT, -d + 4.0) ** 1.1
            a *= 1 + 0.06 * soft.fbm(X / 16, Y / 16, 3)
            # Nothing in the last few pixels at the edge.
            a *= smoothstep(1.0, 6.0, min(X, Y, s - X, s - Y))
            # Light from the top left, a faint darker underside.
            u, v = (X - c) / c, (Y - c) / c
            g = 0.93 - 0.045 * (u + v) - 0.07 * smoothstep(0.0, 0.8, v) + 0.015 * soft.fbm(X / 16 + 3, Y / 16 + 7, 2)
            i = y * s + x
            img.r[i] = clamp(g)
            img.g[i] = clamp(g + 0.004)
            img.b[i] = clamp(g + 0.012)
            img.a[i] = clamp(a)
    return img.save("puff.png")


# A claw gash, 64 x 256, drawn upright (blended, tinted pale silver): its base at the bottom (CLAW_BASE), its tip at the
# top (CLAW_TIP); a torn gash, widest (CLAW_HALF either side) CLAW_WIDE of the way up, pointed at both ends, bowing
# CLAW_BOW to one side; its inside near black, a thin bright rim along both torn edges (brighter on the left, toward
# the light), a faint pale glow outside it. Supersampled 4 x 4. The tearing repeats every few pixels down it, so it stays
# ragged stretched four times its length.
CLAW_BASE, CLAW_TIP, CLAW_WIDE, CLAW_HALF, CLAW_BOW = 250.0, 6.0, 0.4, 19.0, 4.0
CLAW_DARK = (0.05, 0.05, 0.055)


def claw():
    w, h = 64, 256
    img = white(w, h)
    tear = (Noise(5201, 4, 256), Noise(5202, 4, 256))
    L = CLAW_BASE - CLAW_TIP

    def edges(Y):
        t = (CLAW_BASE - Y) / L
        tc = clamp(t)
        prof = math.sin(0.5 * math.pi * (tc / CLAW_WIDE if tc < CLAW_WIDE else (1 - tc) / (1 - CLAW_WIDE))) ** 0.9
        if t <= 0 or t >= 1:
            prof = 0.0
        hw = CLAW_HALF * prof
        mid = 30.0 + CLAW_BOW * math.sin(math.pi * tc) + 1.5 * (tc - 0.5)
        rag = [n.fbm(0.5 + 2 * k, Y / 4.5, 3) for k, n in enumerate(tear)]
        torn = 0.10 * hw + 0.9 * min(1.0, hw)
        return mid - hw - torn * rag[0], mid + hw + torn * rag[1], prof

    for y in range(h):
        rows = [edges(y + (j + 0.5) / 4) for j in range(4)]
        for x in range(w):
            pr = pg = pb = pa = 0.0
            for j in range(4):
                xl, xr, prof = rows[j]
                rim_w = 0.7 + 1.3 * prof ** 0.5
                for i in range(4):
                    X = x + (i + 0.5) / 4
                    dl, dr = xl - X, X - xr
                    d = max(dl, dr) if xr > xl else 99.0
                    if prof <= 0:
                        continue
                    if d < -rim_w:
                        # The inside: near black, a touch lighter toward the right wall (the one facing the light).
                        k = 0.05 * smoothstep(-rim_w - 4.0, -rim_w, dr)
                        col, a = (CLAW_DARK[0] + k, CLAW_DARK[1] + k, CLAW_DARK[2] + k), 0.95
                    elif d <= 0.25:
                        left = dl > dr
                        col, a = ((1.0, 1.0, 1.0), 1.0) if left else ((0.80, 0.81, 0.83), 0.92)
                    else:
                        a = 0.32 * math.exp(-((d - 0.25) / 3.2) ** 2) * prof ** 0.5 * (1.0 if dl > dr else 0.75)
                        col = (1.0, 1.0, 1.0)
                    pr += col[0] * a
                    pg += col[1] * a
                    pb += col[2] * a
                    pa += a
            if pa <= 0:
                continue
            i = y * w + x
            img.r[i], img.g[i], img.b[i] = pr / pa, pg / pa, pb / pa
            img.a[i] = clamp(pa / 16)
    return img.save("claw.png")


# A glowing eye, 64 x 64, white: an almond, slanted up to its outer corner, a bright core and a soft glow.
def eye():
    s = 64
    img = white(s, s)
    c = s / 2
    ang = math.radians(-14)
    ca, sa = math.cos(ang), math.sin(ang)
    for y in range(s):
        for x in range(s):
            px, py = x + 0.5 - c, y + 0.5 - c
            u, v = px * ca + py * sa, -px * sa + py * ca
            # An almond: a lens, its lower lid a little flatter.
            d = lens_d(v * (1.15 if v > 0 else 1.0), u, 0, 0, 6.6, 19.0)
            body_ = clamp(0.5 - d / 0.9)
            core = math.exp(-((u / 7.5) ** 2 + (v / 2.6) ** 2))
            g = 0.45 * math.exp(-(max(d, 0) / 5.0) ** 2) + 0.2 * math.exp(-(max(d, 0) / 11.0) ** 2)
            a = max(body_ * (0.62 + 0.38 * core), g)
            a *= 1 - smoothstep(26, 31, math.hypot(px, py))
            img.a[y * s + x] = clamp(a)
    return img.save("eye.png")


# A rain streak, 64 x 64, white: thin, a little leaning, soft at both ends, about RAIN_LEN long, centred.
RAIN_LEN = 40.0


def rain():
    s = 64
    img = white(s, s)
    c = s / 2
    lean = 0.08
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            t = (Y - (c - RAIN_LEN / 2)) / RAIN_LEN
            if t < 0 or t > 1:
                continue
            mid = c + (Y - c) * lean
            dx = X - mid
            along = math.sin(math.pi * t) ** 1.2 * (0.55 + 0.45 * t)
            a = (0.9 * math.exp(-(dx / 0.75) ** 2) + 0.2 * math.exp(-(dx / 1.6) ** 2)) * along
            img.a[y * s + x] = clamp(a)
    return img.save("rain.png")


# A gaslight ember, 32 x 32, white: a bright soft centre and a faint halo. Nothing reaches its edges.
def mote():
    s = 32
    img = white(s, s)
    c = s / 2
    for y in range(s):
        for x in range(s):
            r = math.hypot(x + 0.5 - c, y + 0.5 - c)
            a = math.exp(-(r / 2.4) ** 2) + 0.35 * math.exp(-(r / 6.0) ** 2)
            a *= 1 - smoothstep(12.0, 15.0, r)
            img.a[y * s + x] = clamp(a)
    return img.save("mote.png")


# --- Controls -------------------------------------------------------------------------------------------------------

def plate(name, field, w=128, h=32, rim_w=2.2, radius=5.0, open_right=False, top_line=None, top_strength=0.0,
          enamel=True, rivets=True, tone_shift=0.0, flat_x=None):
    """A plate: an iron rim round a field (enamel or iron), lit from the top left, a thin highlight along the top.
    open_right: its right end runs off the edge (a tab, attached there), its left end rounded. flat_x: the field's
    look is the same across x between those columns (a three-piece button's middle)."""
    img = Image(w, h)
    cy = h / 2
    hh = h / 2 - 0.5
    if open_right:
        bx0, bx1 = 0.5, w + 16.0
    else:
        bx0, bx1 = 0.3, w - 0.3
    bcx, bhw = (bx0 + bx1) / 2, (bx1 - bx0) / 2

    def outer(x, y):
        return sd_box(x, y, bcx, cy, bhw, hh, radius)

    def inner_d(x, y):
        return sd_box(x, y, bcx, cy, bhw - rim_w, hh - rim_w, max(0.8, radius - rim_w * 0.6))

    shadow(img, (0, 0, w, h), lambda x, y: cover(outer(x, y)), (0.6, 0.9), 0.6, 0.3)

    def field_fn(x, y):
        d = inner_d(x, y)
        hgt = (0.9 * math.sqrt(1 - (1 - clamp(-d / 4.0)) ** 2)) if enamel else 0.3 * clamp(-d / 2.0)
        return cover(d + 0.3), hgt, 0.0

    grain = Noise(5501, 32, 8)

    def tone(x, y):
        t = tone_shift - 0.13 * (y - cy) / hh
        if not enamel and flat_x is None:
            t += 0.03 * grain.fbm(x / 6, y / 3, 2)
        return t

    relief(img, (0, 0, w, h), field_fn, field, depth=1.0, gain=1.0, spec=0.45 if enamel else 0.12,
           gloss=28 if enamel else 10, tone=tone)
    if enamel:
        # A soft glassy sheen across the upper half of the field.
        for y in range(h):
            for x in range(w):
                d = inner_d(x + 0.5, y + 0.5)
                if d > -1.0:
                    continue
                g = 0.10 * math.exp(-(((y + 0.5) - (cy - hh * 0.42)) / 2.4) ** 2) * clamp(-d / 3.0)
                if g > 0.002:
                    img.lighten(y * w + x, (1.0, 1.0, 1.0), g)
    # The rim's shadow on the field's top and left.
    for y in range(h):
        for x in range(w):
            d = -inner_d(x + 0.5, y + 0.5)
            if 0 < d < 2.5:
                top = clamp(1 - (y + 0.5 - (cy - hh + rim_w)) / 3.0)
                img.darken(y * w + x, 0.32 * (1 - d / 2.5) * (0.35 + 0.65 * top))

    def rim(x, y):
        d = outer(x, y)
        di = inner_d(x, y)
        c = cover(d) * clamp(0.5 + di + 0.2)
        t = -d
        hgt = 0.9 * math.sin(clamp(t / rim_w) * math.pi) ** 0.7
        return c, hgt, 0.0

    relief(img, (0, 0, w, h), rim, IRON, depth=1.1, gain=1.1, spec=0.35, gloss=24,
           tone=None if flat_x is not None else (lambda x, y: 0.02 * grain.fbm(x / 4, y / 4, 2)))
    # A thin highlight along the top edge: silver, or the given colour.
    col = top_line or (0.80, 0.84, 0.90)
    k = top_strength or 0.45
    for y in range(h):
        for x in range(w):
            d = -outer(x + 0.5, y + 0.5)
            if d < 0:
                continue
            on_top = clamp(1 - (y + 0.5 - (cy - hh)) / 2.2)
            g = k * math.exp(-((d - 0.9) / 0.55) ** 2) * on_top
            if top_line is not None:
                # A gaslight edge: brighter and spilling a little into the field.
                g += 0.25 * k * math.exp(-((y + 0.5 - (cy - hh + rim_w + 1.0)) / 1.4) ** 2) * clamp(-inner_d(x + 0.5, y + 0.5))
            if g > 0.003:
                img.lighten(y * w + x, col, g)
    if rivets:
        iron = Iron()
        for rx in ((7.0,) if open_right else (6.5, w - 6.5)):
            iron.dome(rx, cy, 1.6, 0.4)
        iron.build(w, h)
        iron.draw(img, SILVER, shade=0.45, offset=(0.5, 0.8), blur=0.6)
    return img.save(name)


def tabs():
    plate("tab.png", CHARCOAL, rim_w=1.8, radius=7.0, open_right=True, enamel=False, tone_shift=-0.02)
    plate("tab_selected.png", WINE, rim_w=1.8, radius=7.0, open_right=True, enamel=True, tone_shift=0.02,
          top_line=GASLIGHT, top_strength=1.0)


def buttons():
    for name, mat, enamel in (("button.png", MOSS, True), ("button_plain.png", CHARCOAL, False),
                              ("button_danger.png", RED, True)):
        plate(name, mat, rim_w=1.8, radius=5.0, enamel=enamel, flat_x=(12, 116),
              tone_shift=-0.12 if mat is RED else 0.0)


def check():
    ok = True
    ok &= check_seam("body.png", across=False)
    ok &= check_seam("body.png", across=True)
    ok &= check_seam("rail.png", across=False)
    ok &= check_seam("arch.png", across=True)
    ok &= check_seam("fence.png", across=True)
    ok &= check_seam("mist.png", across=True)
    for name in ("crest.png", "glow.png", "mote.png", "moon.png", "puff.png", "claw.png", "eye.png", "rain.png"):
        ok &= check_edges(name)
    ok &= check_edges("lamppost.png", ("bottom",))
    ok &= check_edges("beam.png", ("top",))
    ok &= check_edges("rail.png", ("top", "bottom"))
    ok &= check_edges("arch.png", ("left", "right", "top"))
    ok &= check_edges("fence.png", ("left", "right", "bottom"))
    ok &= check_edges("mist.png", ("left", "right", "bottom"))
    ok &= check_edges("corner_tl.png", ("top", "left"))
    ok &= check_edges("corner_tr.png", ("top", "right"))
    ok &= check_edges("corner_bl.png", ("bottom", "left"))
    ok &= check_edges("corner_br.png", ("bottom", "right"))
    for name in ("button.png", "button_plain.png", "button_danger.png"):
        ok &= check_middle(name)
    return ok


MAKERS = [body, rail, arch, fence, mist, crest, glow, lamppost, corners, moon, beam, puff, claw, eye, rain, mote, tabs,
          buttons]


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
