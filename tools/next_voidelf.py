#!/usr/bin/env python3
# Makes the Races - Void Elf theme's art (a BetterBags Next theme): the ren'dorei of the Telogrus Rift, quel'dorei
# elegance twisted by the Void. Silvermoon's sweeping elven arches, leaf filigree and slender points in tarnished
# silver; deep indigo-black void space with a starry sheen; violet void light, a cold teal starlight; tentacles. A void
# starfield for the body; a slender silver rail of leaf curls with violet gems and a winding tendril down the inner side;
# a band of hanging elven arches along the top and a silver trim with a glowing rune inlay along the bottom; the
# ren'dorei crest (a silver leaf-crest cradling a void orb, two tentacles beneath); silver filigree corners drawn for
# each corner; a tentacle curling up; a void swirl, a rift, a tentacle section, runes, a black hole and its accretion
# disk; indigo and violet tabs and buttons. Everything is lit from the top left: silver is drawn as one height field of
# round bars and forged shapes (leaves), its coverage supersampled 4 x 4 at its edges, and shaded. Art in its own colours
# is drawn untinted; light (glow, swirl, tendril, runes, disk, mote) is white or grey, its shape in the alpha, so the
# theme tints it. Every random source is seeded: runs are byte-identical. Standard library only. Run from the addon's
# root:
#   python3 tools/next_voidelf.py              (everything, then the checks)
#   python3 tools/next_voidelf.py body crest   (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "VoidElf")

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
        material = material or SILVER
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



def check_cells(name, cell, limit=10):
    """A sheet of cells: nothing may reach a cell's edge (alpha out of 255)."""
    w, h, rows = read_back(name)
    worst = 0
    for x0 in range(0, w, cell):
        for x in (x0, x0 + cell - 1):
            worst = max(worst, max(rows[y][x][1] for y in range(h)))
    ok = worst <= limit
    print("  cells %-15s edges alpha %d at most%s" % (name, worst, "" if ok else "  <-- FAILS"))
    return ok


# --- Materials ------------------------------------------------------------------------------------------------------
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55.

BODY_MEAN = (0.06, 0.05, 0.10)
# Silver, tarnished: its middle toward (0.4, 0.38, 0.5), its light (0.75, 0.74, 0.85) and up.
SILVER = [(0.0, (0.07, 0.06, 0.11)), (0.3, (0.26, 0.24, 0.35)), (0.55, (0.47, 0.45, 0.58)), (0.8, (0.75, 0.74, 0.85)),
          (1.0, (0.97, 0.96, 1.0))]
TARNISH = [(0.0, (0.05, 0.045, 0.08)), (0.3, (0.18, 0.17, 0.25)), (0.55, (0.36, 0.34, 0.46)), (0.8, (0.56, 0.54, 0.66)),
           (1.0, (0.85, 0.84, 0.94))]
GEM = [(0.0, (0.10, 0.02, 0.22)), (0.3, (0.30, 0.10, 0.58)), (0.55, (0.55, 0.30, 0.95)), (0.8, (0.78, 0.60, 1.0)),
       (1.0, (0.98, 0.94, 1.0))]
NIGHT = [(0.0, (0.01, 0.005, 0.025)), (0.3, (0.025, 0.018, 0.05)), (0.55, (0.045, 0.035, 0.09)),
         (0.8, (0.10, 0.07, 0.19)), (1.0, (0.30, 0.22, 0.50))]
INDIGO = [(0.0, (0.02, 0.018, 0.045)), (0.3, (0.045, 0.04, 0.095)), (0.55, (0.08, 0.07, 0.16)),
          (0.8, (0.15, 0.13, 0.28)), (1.0, (0.42, 0.39, 0.62))]
VOID_ENAMEL = [(0.0, (0.07, 0.02, 0.16)), (0.3, (0.17, 0.06, 0.36)), (0.55, (0.30, 0.13, 0.56)),
               (0.8, (0.50, 0.30, 0.84)), (1.0, (0.86, 0.76, 1.0))]
DANGER = [(0.0, (0.15, 0.01, 0.07)), (0.3, (0.34, 0.03, 0.16)), (0.55, (0.55, 0.07, 0.29)), (0.8, (0.78, 0.24, 0.48)),
          (1.0, (1.0, 0.72, 0.86))]
VIOLET = (0.62, 0.35, 1.0)
VIOLET_HOT = (0.88, 0.76, 1.0)
TEAL = (0.4, 0.85, 0.95)
LAVENDER = (0.86, 0.82, 1.0)
SHADE = (0.01, 0.005, 0.03)


# --- Shapes ---------------------------------------------------------------------------------------------------------

def leaf_sdf(bx, by, ang, length, half_w, bend=0.0):
    """A slender leaf (a vesica) from its stalk at (bx, by) along ang degrees (from up, clockwise) for length, half_w
    across at its widest; bend sweeps its tip sideways (a fraction of its length, + to its right)."""
    a = math.radians(ang)
    dx, dy = math.sin(a), -math.cos(a)
    px, py = math.cos(a), math.sin(a)
    half = length / 2

    def sdf(x, y):
        rx, ry = x - bx, y - by
        u = rx * dx + ry * dy
        v = rx * px + ry * py
        s = u / length
        v -= bend * length * s * s
        return lens_d(v, u, 0.0, half, half_w, half)

    m = half_w + abs(bend) * length + 1
    ex, ey = bx + dx * length, by + dy * length
    box = (min(bx, ex) - m, min(by, ey) - m, max(bx, ex) + m, max(by, ey) + m)
    return sdf, box


def leaf(iron, bx, by, ang, length, half_w, bend=0.0, z=0.3, top=1.0):
    sdf, box = leaf_sdf(bx, by, ang, length, half_w, bend)
    iron.shape(sdf, box, bevel=min(1.4, half_w * 0.8), top=top, z=z, ridge=0.25)


def curl_from(start, c1, c2, end, r_end, turns, cw, n=16, r0=3.2):
    """A bezier sweep into a spiral curl: the spiral's centre r0 from its end, toward the inside of the turn."""
    pts = bezier(start, c1, c2, end, n)
    tx, ty = end[0] - c2[0], end[1] - c2[1]
    tl = math.hypot(tx, ty) or 1.0
    tx, ty = tx / tl, ty / tl
    # The centre is to the side the curl turns toward: right of the heading for clockwise (on screen), else left.
    nx, ny = (-ty, tx) if cw else (ty, -tx)
    cx, cy = end[0] + nx * r0, end[1] + ny * r0
    a0 = math.degrees(math.atan2(end[1] - cy, end[0] - cx))
    pts += spiral(cx, cy, r0, r_end, a0, turns, cw=cw)[1:]
    return pts


def polyline_len(pts):
    L = [0.0]
    for i in range(1, len(pts)):
        L.append(L[-1] + math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]))
    return L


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


def tentacle_field(pts, widths):
    """A tube along pts, half width widths[i] at each point. field(x, y) -> (distance from its axis, half width there,
    arc length, signed distance across (+ to the right of its heading), heading) of its nearest segment (the one
    the pixel is deepest inside), or None."""
    L = polyline_len(pts)
    segs = []
    for i in range(1, len(pts)):
        ax, ay = pts[i - 1]
        bx, by = pts[i]
        m = max(widths[i - 1], widths[i]) + 10
        segs.append((min(ax, bx) - m, min(ay, by) - m, max(ax, bx) + m, max(ay, by) + m, ax, ay, bx, by,
                     widths[i - 1], widths[i], L[i - 1], L[i]))

    def field(x, y):
        best, out = 1e9, None
        for x0, y0, x1, y1, ax, ay, bx, by, wa, wb, sa, sb in segs:
            if x < x0 or x > x1 or y < y0 or y > y1:
                continue
            dx, dy = bx - ax, by - ay
            ll = dx * dx + dy * dy
            t = clamp(((x - ax) * dx + (y - ay) * dy) / ll) if ll > 1e-9 else 0.0
            ex, ey = x - ax - dx * t, y - ay - dy * t
            d = math.hypot(ex, ey)
            w = wa + (wb - wa) * t
            score = d / w if d < w else 1.0 + (d - w)
            if score < best:
                ln = math.sqrt(ll) or 1.0
                hx, hy = dx / ln, dy / ln
                v = (x - ax) * (-hy) + (y - ay) * hx
                best, out = score, (d, w, sa + (sb - sa) * t, v, (hx, hy))
        return out

    field.length = L[-1]
    return field


def tentacle(img, field, sucker_side=1.0, sucker_every=2.4, sucker_from=0.0, sucker_to=0.92, rim=0.85, halo=0.32,
             halo_spread=2.6, body=NIGHT, edge=VIOLET, hot=VIOLET_HOT, box=None):
    """Draws a void tentacle: a dark tube lit from the top left, violet light along both edges (stronger on the lit
    side), a faint row of tiny glowing suckers along one side, a soft violet halo round it."""
    x0, y0, x1, y1 = box or (0, 0, img.w, img.h)
    for y in range(max(0, int(y0)), min(img.h, int(y1))):
        for x in range(max(0, int(x0)), min(img.w, int(x1))):
            X, Y = x + 0.5, y + 0.5
            f = field(X, Y)
            if f is None:
                continue
            d, w, s, v, (hx, hy) = f
            i = y * img.w + x
            if d > w - 0.5:
                g = halo * math.exp(-((d - w) / halo_spread) ** 2)
                if g > 0.003:
                    img.over(i, edge, g)
            c = cover(d - w)
            if c <= 0:
                continue
            q = clamp(v / w, -1.0, 1.0)
            # The tube's normal: across it (right of the heading is (-hy, hx)), out of the page in the middle.
            nx, ny, nz = -hy * q, hx * q, math.sqrt(max(0.0, 1 - q * q))
            diff = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
            col = ramp(body, 0.55 + (diff - LIGHT[2]) * 1.1)
            lit = clamp(0.5 + (nx * LIGHT[0] + ny * LIGHT[1]) * 1.4)
            e = math.exp(-((1 - abs(q)) / 0.2) ** 2) * rim * (0.45 + 0.55 * lit)
            col = mix(col, edge, clamp(e))
            col = mix(col, hot, clamp(math.exp(-((1 - abs(q)) / 0.07) ** 2) * rim * 0.7 * lit))
            # The suckers: small rings along one side.
            sl = s / field.length
            if sucker_from <= sl <= sucker_to and w > 1.6:
                sp = sucker_every * w
                k = (s % sp) - sp / 2
                rr = 0.24 * w
                dd = math.hypot(k, (q - 0.5 * sucker_side) * w)
                ring = math.exp(-((dd - rr) / 0.45) ** 2) * 0.6 + math.exp(-(dd / (rr * 0.6)) ** 2) * 0.25
                col = mix(col, hot, clamp(ring * 0.75))
            hv = max(0.0, nx * HALF[0] + ny * HALF[1] + nz * HALF[2])
            sp_ = 0.25 * hv ** 30
            col = (min(1, col[0] + sp_), min(1, col[1] + sp_), min(1, col[2] + sp_ * 1.1))
            img.over(i, col, c)


def gem(img, cx, cy, r, glow=0.4, mount=True):
    """A small domed void gem, glowing, in a fine silver bezel."""
    if glow:
        glow_at(img, cx, cy, r * 1.8, glow, VIOLET, cut=r * 4.5)
    if mount:
        rb = r + 1.0
        relief(img, (cx - rb - 2, cy - rb - 2, cx + rb + 2, cy + rb + 2),
               lambda x, y: (cover(math.hypot(x - cx, y - cy) - rb),
                             0.3 + 0.25 * clamp((rb - math.hypot(x - cx, y - cy)) / 1.0), 0.0),
               SILVER, depth=2.5, gain=1.2, spec=0.6, gloss=20)
    relief(img, (cx - r - 2, cy - r - 2, cx + r + 2, cy + r + 2),
           lambda x, y: (cover(math.hypot(x - cx, y - cy) - r),
                         0.3 + 0.6 * math.sqrt(max(0.0, 1 - (math.hypot(x - cx, y - cy) / r) ** 2)), 0.0),
           GEM, depth=r * 0.8, gain=1.3, spec=0.9, gloss=30, ambient=0.03)


def wrap_d(a, period):
    return ((a + period / 2) % period) - period / 2


# --- Resting art ----------------------------------------------------------------------------------------------------

# The body, 256 x 256, opaque, tiled both ways: void space. An indigo-black ground, violet nebula clouds and finer wisps,
# fainter teal filaments, pinprick stars (a few brighter, with a faint cross). Noise repeats over 256 and the stars'
# distances wrap, so it tiles exactly. The ground is rescaled so the whole averages BODY_MEAN.
def body():
    s = 256
    n = s * s
    # Sampled on diagonal axes (u, v = x + y, x - y over a cell size dividing 256 by the noise's period, so it still
    # repeats over 256 both ways) and warped by more such noise: no grid-aligned blocks.
    cloud = Noise(7101, 4, 4)
    warp = Noise(7107, 4, 4)
    warp2 = Noise(7108, 4, 4)
    wisp = Noise(7102, 8, 8)
    teal = Noise(7103, 8, 8)
    fine = Noise(7104, 64, 64)
    mask = Noise(7105, 4, 4)
    img = Image(s, s, (0.028, 0.022, 0.058, 1.0))
    for y in range(s):
        for x in range(s):
            i = y * s + x
            cu, cv = (x + y) / 64, (x - y) / 64
            wu = 0.7 * warp.fbm(cu + 1, cv + 2, 3)
            wv = 0.7 * warp2.fbm(cu + 3, cv + 1, 3)
            c = cloud.fbm(cu + wu, cv + wv, 4)
            img.over(i, (0.20, 0.10, 0.42), 0.6 * smoothstep(-0.15, 0.7, c))
            img.over(i, (0.03, 0.02, 0.07), 0.35 * smoothstep(0.0, -0.6, c))
            fu, fv = (x + y) / 32 + 1.6 * wu, (x - y) / 32 + 1.6 * wv
            w = 1 - abs(wisp.fbm(fu, fv, 3))
            img.over(i, (0.42, 0.24, 0.78), 0.2 * w ** 14 * smoothstep(-0.2, 0.5, c))
            t = 1 - abs(teal.fbm(fv + 3, fu + 5, 3))
            img.over(i, (0.12, 0.42, 0.52), 0.15 * t ** 16 * smoothstep(0.0, 0.5, mask.fbm(cv + 2, cu, 2)))
            img.over(i, (0.0, 0.0, 0.0), 0.06 * (0.5 + 0.5 * fine.fbm(x / 4, y / 4, 2)))
    # Stars, drawn into their own layer and added.
    star = [[0.0] * n, [0.0] * n, [0.0] * n]
    rng = random.Random(7106)
    tints = [(1.0, 1.0, 1.0), LAVENDER, (0.80, 0.95, 1.0), (0.9, 0.8, 1.0)]
    stars = []
    for _ in range(300):
        stars.append((rng.uniform(0, s), rng.uniform(0, s), rng.uniform(0.12, 0.42), rng.uniform(0.38, 0.55),
                      tints[rng.randrange(4)], 0.0))
    for _ in range(16):
        stars.append((rng.uniform(0, s), rng.uniform(0, s), rng.uniform(0.6, 0.85), rng.uniform(0.55, 0.7),
                      tints[rng.randrange(4)], rng.uniform(0.12, 0.22)))
    for sx, sy, b, sig, tint, spike in stars:
        R = 5 if spike else 2
        for j in range(int(sy) - R, int(sy) + R + 1):
            for k in range(int(sx) - R, int(sx) + R + 1):
                dx = wrap_d(k + 0.5 - sx, s)
                dy = wrap_d(j + 0.5 - sy, s)
                a = b * math.exp(-(dx * dx + dy * dy) / (2 * sig * sig))
                if spike:
                    a += spike * (math.exp(-(dy / 0.45) ** 2) * clamp(1 - abs(dx) / 4.5) +
                                  math.exp(-(dx / 0.45) ** 2) * clamp(1 - abs(dy) / 4.5))
                if a < 0.002:
                    continue
                i = (j % s) * s + (k % s)
                for c in range(3):
                    star[c][i] += a * tint[c]
    chans = [img.r, img.g, img.b]
    before = tuple(sum(ch) / n for ch in chans)
    for c in range(3):
        k = 1.0
        for _ in range(4):
            vals = [min(1.0, v * k + a) for v, a in zip(chans[c], star[c])]
            k *= BODY_MEAN[c] / (sum(vals) / n)
        chans[c][:] = [min(1.0, v * k + a) for v, a in zip(chans[c], star[c])]
    img.r, img.g, img.b = chans
    print("  body mean RGB (%.4f, %.4f, %.4f), ground before (%.3f, %.3f, %.3f)" % (
        sum(img.r) / n, sum(img.g) / n, sum(img.b) / n, before[0], before[1], before[2]))
    return img.save("body.png")


# The filigree, 32 x 256, repeating down the bag's inner side: a slender silver stem swaying gently, leaf curls off it
# alternating sides every 32 or so (each a sweep into a fine spiral, a leaf hanging from it), a pointed silver setting
# with a violet void gem at FILI_GEMS, and a faint violet tendril winding round the stem, behind it then in front.
FILI_W, FILI_H = 32, 256
FILI_GEMS = (64, 192)
FILI_CURLS = ((96, 1), (128, -1), (160, 1), (224, -1), (0, 1), (32, -1))


def fili_x(y):
    return FILI_W / 2 + 0.9 * math.sin(TAU * y / 128)


def fili_tendril(y):
    ph = TAU * y / 64 + 0.6
    return FILI_W / 2 + 6.2 * math.sin(ph), math.cos(ph), 6.2 * TAU / 64 * math.cos(ph)


def filigree():
    w, h = FILI_W, FILI_H
    img = Image(w, h)
    iron = Iron()
    iron.bar([(fili_x(y), y) for y in range(-4, h + 5, 2)], 1.15, z=0.5)
    for y0, sd in FILI_CURLS:
        x0 = fili_x(y0)
        pts = curl_from((x0, y0), (x0 + sd * 3.5, y0 - 3), (x0 + sd * 9, y0 - 6), (x0 + sd * 9.5, y0 - 13), 0.7, 0.85,
                        cw=(sd < 0), n=16)
        iron.bar(pts, 0.85, 0.42, z=0.35, knob=0.65)
        leaf(iron, x0 + sd * 0.8, y0 + 0.5, 180 - sd * 62, 10.5, 2.2, bend=-sd * 0.12, z=0.25, top=0.9)
        leaf(iron, x0 + sd * 2.5, y0 - 4.5, sd * 38, 6.0, 1.3, bend=sd * 0.1, z=0.2, top=0.7)
    for gy in FILI_GEMS:
        cx = fili_x(gy)
        iron.shape(lambda x, y, cx=cx, gy=gy: abs(lens_d(x, y, cx, gy, 5.6, 11.5)) - 1.05,
                   (cx - 8, gy - 14, cx + 8, gy + 14), bevel=0.9, top=1.0, z=0.6)
        leaf(iron, cx, gy - 11.0, 0, 6.0, 1.2, z=0.5, top=0.8)
        leaf(iron, cx, gy + 11.0, 180, 6.0, 1.2, z=0.5, top=0.8)
    iron.tile(py=h)
    iron.build(w, h)

    def tendril(front):
        for y in range(h):
            for x in range(w):
                X, Y = x + 0.5, y + 0.5
                tx, c, slope = fili_tendril(Y)
                d = abs(X - tx) / math.sqrt(1 + slope * slope)
                k = smoothstep(-0.2, 0.2, c) if front else smoothstep(0.2, -0.2, c)
                a = k * (0.55 * clamp(0.5 - (d - 0.45) / 0.8) + 0.16 * math.exp(-(d / 1.8) ** 2))
                if a > 0.003:
                    img.over(y * w + x, mix(VIOLET, VIOLET_HOT, clamp(0.6 - d)), a)

    tendril(False)
    for gy in FILI_GEMS:
        glow_at(img, fili_x(gy), gy, 6.0, 0.4, VIOLET, cut=14)
    iron.draw(img, SILVER, shade=0.5, offset=(1.0, 1.4), blur=0.9, spec=0.6,
              tone=lambda x, y: 0.03 * Noise(7201, 8, 64).at(x / 4, y / 4) - 0.02)
    for gy in FILI_GEMS:
        cx = fili_x(gy)
        relief(img, (cx - 6, gy - 12, cx + 6, gy + 12),
               lambda x, y, cx=cx, gy=gy: (cover(lens_d(x, y, cx, gy, 4.6, 10.4)), 0.3, 0.0), NIGHT, depth=1)
        relief(img, (cx - 6, gy - 12, cx + 6, gy + 12),
               lambda x, y, cx=cx, gy=gy: (cover(lens_d(x, y, cx, gy, 3.6, 8.6)),
                                           0.2 + 0.7 * math.sqrt(clamp(-lens_d(x, y, cx, gy, 3.6, 8.6) / 3.0)), 0.0),
               GEM, depth=3.5, gain=1.3, spec=0.9, gloss=30)
        glow_at(img, cx - 0.8, gy - 2.5, 1.6, 0.6, (1.0, 0.96, 1.0), cut=3)
    tendril(True)
    return img.save("filigree.png")


# The arch along the top, 128 x 32, repeating along: a fine silver line along the top edge with a finer one under it;
# hanging below, two elven arches a tile (one every 64, centres ARCH_POINTS), each an ogee sweeping down from the cusps
# into a slender point, a finer ogee inside it, a small leaf hanging at each cusp, a violet glint at each point.
ARCH_POINTS = (32, 96)
ARCH_TIP = 24.0


def arch():
    w, h = 128, 32
    img = Image(w, h)
    iron = Iron()
    iron.bar([(-8, 2.0), (w + 8, 2.0)], 1.25, z=0.5)
    iron.bar([(-8, 5.0), (w + 8, 5.0)], 0.5, z=0.3)
    for cx in ARCH_POINTS:
        for sd in (-1, 1):
            outer = bezier((cx + sd * 32, 2.5), (cx + sd * 32, 14), (cx + sd * 6, 12), (cx, ARCH_TIP), 30)
            iron.bar(outer, 1.0, 0.45, z=0.45)
            inner = bezier((cx + sd * 22, 5.0), (cx + sd * 22, 11.5), (cx + sd * 4.5, 10.5), (cx, ARCH_TIP - 6.5), 24)
            iron.bar(inner, 0.55, 0.32, z=0.35)
            # A small curl inside each half, off the outer line.
            pts = curl_from((cx + sd * 27, 9.0), (cx + sd * 24, 13.0), (cx + sd * 19, 15.0), (cx + sd * 16, 14.0),
                            0.5, 0.75, cw=(sd > 0), n=10)
            iron.bar(pts, 0.5, 0.3, z=0.3, knob=0.5)
        cusp = cx + 32
        leaf(iron, cusp, 9.0, 180, 8.5, 1.5, z=0.4, top=0.8)
    iron.tile(px=w)
    iron.build(w, h)
    iron.draw(img, SILVER, shade=0.5, offset=(0.9, 1.3), blur=0.8, spec=0.6)
    for cx in ARCH_POINTS:
        glow_at(img, cx, ARCH_TIP + 1.0, 2.2, 0.75, VIOLET, cut=5.5)
        glow_at(img, cx, ARCH_TIP + 1.0, 0.9, 0.9, VIOLET_HOT, cut=2.2)
    return img.save("arch.png")


# The trim, 128 x 16, repeating along: a slim silver band (rows 2 to 14) with rounded rims, a dark channel down its
# middle inlaid with glowing violet void runes: a dot every 16, a small rune between.
def trim():
    w, h = 128, 16
    img = Image(w, h)
    cy = 8.0
    grain = Noise(7401, 32, 4)

    def band_cov(x, y):
        return clamp(6.0 + 0.5 - abs(y - cy))

    shadow(img, (0, 0, w, h), band_cov, (0.0, 1.2), 0.8, 0.45)

    def band(x, y):
        a = abs(y - cy)
        hh = 0.5 + 0.3 * math.sin(clamp((a - 3.3) / 2.7) * math.pi) - 0.25 * smoothstep(3.6, 3.0, a)
        return band_cov(x, y), hh, 0.3 * math.exp(-((a - 3.2) / 0.45) ** 2)

    relief(img, (0, 0, w, h), band, SILVER, depth=3, gain=1.15, spec=0.55, gloss=22,
           tone=lambda x, y: 0.03 * grain.fbm(x / 6, y / 3, 2) - 0.04)
    for y in range(h):
        for x in range(w):
            a = abs(y + 0.5 - cy)
            k = clamp(3.0 - a + 0.5)
            if k > 0:
                img.over(y * w + x, (0.035, 0.025, 0.07), 0.95 * k)
                # The rim above shades the channel's top.
                img.darken(y * w + x, 0.35 * clamp(1 - (y + 0.5 - (cy - 3.0)) / 2.0))
    lines = Lines(margin=6)
    for k in range(-1, 9):
        x0 = 16 * k + 8
        if k % 2 == 0:
            lines.add([(x0, cy - 1.6), (x0 + 1.6, cy), (x0, cy + 1.6), (x0 - 1.6, cy), (x0, cy - 1.6)])
        else:
            lines.add([(x0, cy - 2.2), (x0, cy + 2.2)])
            lines.add([(x0 - 2.0, cy - 0.6), (x0, cy + 0.9), (x0 + 2.0, cy - 0.6)])
    lines.build(w, h)
    strokes(img, lines, core=0.9, width=0.35, halo=0.35, spread=1.6, col=VIOLET, hot=VIOLET_HOT,
            window=lambda x, y: clamp(3.4 - abs(y - cy)))
    return img.save("trim.png")


# The crest, 128 x 128: the ren'dorei crest. A void orb at CREST_ORB (a black sphere, a few stars in it, a thin violet
# event-horizon ring) cradled by two swept silver wings of leaves rising from a clasp beneath it; two slender void
# tentacles curling out from under the orb. Nothing reaches its edges.
CREST_ORB, ORB_R = (64.0, 56.0), 17.0


def crest():
    s = 128
    img = Image(s, s)
    ox, oy = CREST_ORB
    iron = Iron()
    for sd in (-1, 1):
        def P(x, y, sd=sd):
            return (64 + sd * (x - 64), y)

        stem = bezier(P(62, 98), P(40, 98), P(20, 82), P(19, 58), 30)[:-1] + \
            bezier(P(19, 58), P(18, 40), P(26, 24), P(42, 14), 26)
        iron.bar(stem, 1.5, 0.45, z=0.5)
        # Leaves along the outer side, pointing out and up, smaller toward the tip; a few finer ones inside.
        L = polyline_len(stem)
        tot = L[-1]
        ex, ey = stem[-1]
        hx, hy = ex - stem[-3][0], ey - stem[-3][1]
        leaf(iron, ex, ey, math.degrees(math.atan2(hx, -hy)), 8.0, 1.6, z=0.3, top=0.9)
        for k, f in enumerate((0.1, 0.22, 0.34, 0.46, 0.58, 0.70, 0.81, 0.91)):
            i = min(range(len(L)), key=lambda j: abs(L[j] - f * tot))
            (ax, ay), (bx, by) = stem[max(0, i - 1)], stem[min(len(stem) - 1, i + 1)]
            heading = math.degrees(math.atan2(bx - ax, -(by - ay)))
            size = 1 - f * 0.55
            out = heading - sd * 52
            leaf(iron, stem[i][0], stem[i][1], out, 15.0 * size, 2.9 * size, bend=-sd * 0.16, z=0.3, top=1.0)
            if k in (2, 4, 6):
                leaf(iron, stem[i][0], stem[i][1], heading + sd * 48, 8.5 * size, 1.7 * size, bend=sd * 0.12, z=0.25,
                     top=0.8)
    # The clasp: a pointed lens across the stems' roots, a small leaf hanging from it.
    iron.shape(lambda x, y: lens_d(y, x, 99.0, 64.0, 3.4, 8.5), (54, 94, 74, 104), bevel=1.0, top=1.2, z=0.7, ridge=0.2)
    leaf(iron, 64, 102.0, 180, 13.0, 2.0, z=0.4, top=0.9)
    iron.build(s, s)
    glow_at(img, ox, oy, 22.0, 0.32, VIOLET, cut=40)
    iron.draw(img, SILVER, shade=0.5, offset=(1.2, 1.7), blur=1.1, spec=0.6,
              tone=lambda x, y: 0.035 * Noise(7501, 16, 16).fbm(x / 6, y / 6, 2))
    gem(img, 64, 99.0, 2.4, glow=0.35)
    # The tentacles, from under the orb out and down, curling at their tips.
    for sd in (-1, 1):
        def P(x, y, sd=sd):
            return (64 + sd * (x - 64), y)

        pts = curl_from(P(59, 70), P(57, 90), P(42, 82), P(36, 96), 0.6, 1.05, cw=(sd < 0), n=28, r0=4.6)
        L = polyline_len(pts)
        widths = [3.4 * (1 - l / L[-1]) ** 0.9 + 0.45 for l in L]
        f = tentacle_field(pts, widths)
        tentacle(img, f, sucker_side=-sd, sucker_every=2.6, sucker_from=0.2, sucker_to=0.7, halo=0.3,
                 halo_spread=2.0, box=(0, 60, s, 124))
    # The orb: black, a faint violet sheen on its lower right, a soft lit rim at its top left, a few stars inside.
    rng = random.Random(7502)
    inner = [(ox + rng.uniform(-11, 11), oy + rng.uniform(-11, 11), rng.uniform(0.25, 0.7)) for _ in range(9)]
    for y in range(int(oy - 32), int(oy + 32)):
        for x in range(int(ox - 32), int(ox + 32)):
            X, Y = x + 0.5, y + 0.5
            r = math.hypot(X - ox, Y - oy)
            i = y * s + x
            ring = ORB_R + 1.6
            g = 0.38 * math.exp(-((r - ring) / 3.6) ** 2)
            if g > 0.003:
                img.over(i, VIOLET, g)
            c = cover(r - ORB_R)
            if c > 0:
                q = r / ORB_R
                col = (0.012, 0.006, 0.03)
                ux, uy = (X - ox) / max(r, 1e-6), (Y - oy) / max(r, 1e-6)
                col = mix(col, (0.22, 0.10, 0.42), 0.55 * q ** 6 * clamp(0.5 + 0.6 * (ux + uy)))
                col = mix(col, (0.55, 0.50, 0.75), 0.25 * q ** 10 * clamp(-(ux + uy) * 0.8))
                for sx, sy, b in inner:
                    if math.hypot(sx - ox, sy - oy) < ORB_R - 3:
                        col = mix(col, (0.92, 0.9, 1.0), b * math.exp(-((X - sx) ** 2 + (Y - sy) ** 2) / 0.35))
                img.over(i, col, c)
            e = 0.95 * math.exp(-((r - ring) / 0.65) ** 2)
            if e > 0.003:
                img.over(i, mix(VIOLET, VIOLET_HOT, math.exp(-((r - ring) / 0.4) ** 2)), clamp(e))
    return img.save("crest.png")


# A soft round glow, 128 x 128, white (its shape in the alpha; tinted, added), fading to nothing well before its edges.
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


# A void tentacle, 64 x 256, in its own colours: rising from the bottom row (its base CURL_BASE half wide, cut by the
# edge), swaying in an S and curling over at the top into a fine tip; dark indigo-black, lit from the top left, violet
# light along its edges, a row of faint glowing suckers along its inner side, a soft violet halo.
CURL_BASE = 11.0


def curl_path():
    a = bezier((32, 262), (32, 214), (14, 194), (16, 150), 40)[:-1]
    b = bezier((16, 150), (18, 104), (48, 98), (46, 52), 40)[:-1]
    c = spiral(29.0, 52.0, 17.0, 4.5, 0.0, 0.95, cw=False)
    return a + b + c


def curl():
    w, h = 64, 256
    img = Image(w, h)
    pts = curl_path()
    L = polyline_len(pts)
    widths = [CURL_BASE * (1 - l / L[-1]) ** 0.75 + 0.6 for l in L]
    f = tentacle_field(pts, widths)
    tentacle(img, f, sucker_side=-1.0, sucker_every=2.3, sucker_from=0.05, sucker_to=0.9, halo=0.32, halo_spread=2.6)
    return img.save("curl.png")


# A void rift swirl, 128 x 128, white (tinted violet, added): three thin spiral arms of light round a dark middle, a
# faint haze between them, nothing at its edges.
def swirl():
    s = 128
    img = white(s, s)
    c = s / 2
    for y in range(s):
        for x in range(s):
            px, py = x + 0.5 - c, y + 0.5 - c
            r = math.hypot(px, py)
            if r < 0.5:
                continue
            th = math.atan2(py, px)
            env = smoothstep(4.0, 15.0, r) * (1 - smoothstep(36.0, 58.0, r))
            a = 0.0
            for arms, twist, wid, k in ((3, 2.4, 1.1, 1.0), (4, 2.9, 0.7, 0.4)):
                ph = (arms * (th - twist * math.log(r / 6.0)) / TAU) % 1.0
                dd = min(ph, 1 - ph) * TAU * r / arms / math.sqrt(1 + (twist * arms / 1.0) ** 2 / arms ** 2)
                width = wid + r * 0.025
                a += k * (0.95 * math.exp(-(dd / width) ** 2) + 0.25 * math.exp(-(dd / (width * 3.5)) ** 2))
            a = a * env * (1.15 - r / 70)
            a += 0.12 * math.exp(-(r / 26) ** 2) * smoothstep(3.0, 12.0, r)
            img.a[y * s + x] = clamp(a)
    return img.save("swirl.png")


# The corner pieces, 64 x 64 each: silver elven filigree for one corner. Two slender arms along its two edges (CORNER_E
# in) ending in leaves, a sweep into a curl off each with a leaf, a long slender leaf pointing in along the diagonal,
# and a violet gem on a pointed mount at the corner. Drawn in corner space (u, v from the corner along its two edges,
# symmetrical about the diagonal) and evaluated where each corner's pixels land, so each is lit from the top left.
CORNER_E = 4.0


def corner_iron():
    iron = Iron()
    e = CORNER_E
    for horiz in (True, False):
        def P(u, v, horiz=horiz):
            return (u, v) if horiz else (v, u)

        iron.bar([P(e, e), P(44, e)], 1.3, 0.75, z=0.5)
        # The leaf at the arm's end, leaning a little inward.
        sdf, box = leaf_sdf(44, e, 90, 15, 2.1, bend=0.06)
        if horiz:
            iron.shape(sdf, box, bevel=1.2, top=1.0, z=0.4, ridge=0.25)
        else:
            iron.shape(lambda x, y, f=sdf: f(y, x), (box[1], box[0], box[3], box[2]), bevel=1.2, top=1.0, z=0.4,
                       ridge=0.25)
        pts = curl_from((14, e), (18, e + 6), (26, e + 9.5), (33, e + 8.5), 0.6, 0.85, cw=False, n=16)
        iron.bar([P(*q) for q in pts], 0.85, 0.42, z=0.35, knob=0.6)
        # A small leaf off the sweep, and a fine line under the arm.
        sdf2, box2 = leaf_sdf(21, e + 7.0, 118, 7.5, 1.4, bend=0.1)
        if horiz:
            iron.shape(sdf2, box2, bevel=1.0, top=0.8, z=0.3, ridge=0.2)
        else:
            iron.shape(lambda x, y, f=sdf2: f(y, x), (box2[1], box2[0], box2[3], box2[2]), bevel=1.0, top=0.8, z=0.3,
                       ridge=0.2)
        iron.bar([P(34, e + 3.2), P(50, e + 3.2)], 0.45, 0.3, z=0.25)
    # The diagonal leaf, a long slender elven point.
    iron.shape(lambda x, y: leaf_sdf(e + 3, e + 3, 135, 24, 2.1)[0](x, y), (0, 0, 30, 30), bevel=1.3, top=1.1, z=0.5,
               ridge=0.3)
    # The gem's mount: a small pointed diamond.
    iron.shape(lambda x, y: sd_box((x - y) / math.sqrt(2), (x + y) / math.sqrt(2), 0, (e + 1.5) * math.sqrt(2), 4.2,
                                   4.2, 1.0),
               (e - 6, e - 6, e + 9, e + 9), bevel=1.0, top=1.2, z=0.8)
    iron.build(64, 64)
    return iron


def corners():
    s = 64
    iron = corner_iron()
    e = CORNER_E + 1.5
    for name, fx, fy in (("corner_tl.png", False, False), ("corner_tr.png", True, False),
                         ("corner_bl.png", False, True), ("corner_br.png", True, True)):
        img = Image(s, s)

        def mapping(x, y, fx=fx, fy=fy):
            return (s - x if fx else x), (s - y if fy else y)

        iron.draw(img, SILVER, shade=0.5, offset=(1.0, 1.4), blur=0.9, spec=0.6, mapping=mapping)
        gem(img, s - e if fx else e, s - e if fy else e, 2.3, glow=0.35, mount=False)
        img.save(name)


# A tear in space, 64 x 256, in its own colours (drawn blended), upright: a pointed almond slit from RIFT_TIPS, widest
# in the middle (RIFT_HALF either side), its edges ragged; inside near-black with a faint violet depth and a few faint
# stars; its edges bright white-violet; a soft violet glow outside, gone before the image's edges.
RIFT_TIPS, RIFT_HALF = (12.0, 244.0), 16.0


def rift():
    w, h = 64, 256
    img = Image(w, h)
    rag = Noise(7801, 4, 64)
    rag2 = Noise(7802, 4, 64)
    depth = Noise(7803, 8, 32)
    top, bot = RIFT_TIPS
    mid, half = (top + bot) / 2, (bot - top) / 2
    rng = random.Random(7804)
    stars = [(rng.uniform(24, 40), rng.uniform(60, 196), rng.uniform(0.25, 0.6)) for _ in range(14)]

    def geom(X, Y):
        t = (Y - mid) / half
        cx = w / 2 + 1.6 * math.sin(Y / 40.0)
        hw = RIFT_HALF * max(0.0, 1 - t * t) ** 0.85
        hw_l = hw * (1 + 0.12 * rag.fbm(1, Y / 6, 3)) + 0.7 * rag2.at(0.5, Y / 2.0)
        hw_r = hw * (1 + 0.12 * rag.fbm(3, Y / 6, 3)) + 0.7 * rag2.at(2.5, Y / 2.0)
        if abs(t) >= 1:
            return 1e3, cx
        dx = X - cx
        d = dx - hw_r if dx > 0 else -dx - hw_l
        return d, cx

    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            i = y * w + x
            d, cx = geom(X, Y)
            if d > 900:
                # Past the tips: only the glow, round them.
                d = min(math.hypot(X - w / 2, Y - top), math.hypot(X - w / 2, Y - bot))
            edge_fade = smoothstep(0.0, 9.0, min(X, w - X, Y, h - Y))
            g = (0.55 * math.exp(-(max(d, 0) / 5.5) ** 2) + 0.2 * math.exp(-(max(d, 0) / 11.0) ** 2)) * edge_fade
            if d > -1 and g > 0.003:
                img.over(i, VIOLET, clamp(g))
            # Supersampled inside: 4 x 4 near its edge.
            if d < -1.5:
                c = 1.0
            elif d > 1.5:
                c = 0.0
            else:
                n = 0
                for j in range(4):
                    for k in range(4):
                        if geom(X + (k + 0.5) / 4 - 0.5, Y + (j + 0.5) / 4 - 0.5)[0] < 0:
                            n += 1
                c = n / 16
            if c > 0:
                dd = depth.fbm(X / 8, Y / 8, 3)
                col = mix((0.008, 0.004, 0.02), (0.16, 0.07, 0.32), 0.35 * smoothstep(-0.2, 0.8, dd) *
                          clamp(1 + d / 12) )
                for sx, sy, b in stars:
                    col = mix(col, (0.9, 0.88, 1.0), b * math.exp(-((X - sx) ** 2 + (Y - sy) ** 2) / 0.4))
                img.over(i, col, c)
            # The bright ragged edge: white at its line, violet beside.
            e = math.exp(-(d / 0.9) ** 2)
            if e > 0.003:
                flick = 0.75 + 0.25 * rag2.at(1.5, Y / 1.5)
                img.over(i, mix(VIOLET, (1.0, 0.97, 1.0), math.exp(-(d / 0.5) ** 2)), clamp(e * flick))
    return img.save("rift.png")


# A tentacle section, 64 x 256, white and grey (tinted violet, blended), upright and straight (stretched along a curve
# in pieces): a dark core (TENDRIL_HALF either side of the middle) shaded as a tube, a pale rim along both edges
# (brighter on the left), a faint row of round suckers along its right side every 32 (so pieces repeat), a soft faint
# glow outside, gone before the sides.
TENDRIL_HALF = 25.0


def tendril():
    w, h = 64, 256
    img = Image(w, h)
    cx = w / 2
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            v = (X - cx) / TENDRIL_HALF
            d = (abs(X - cx) - TENDRIL_HALF)
            i = y * w + x
            if d > -0.5:
                g = 0.3 * math.exp(-(max(d, 0) / 2.2) ** 2) * (1 - smoothstep(4.0, 6.0, d))
                if g > 0.003:
                    img.over(i, (1.0, 1.0, 1.0), g)
            c = cover(d)
            if c <= 0:
                continue
            q = clamp(v, -1, 1)
            core = 0.06 + 0.05 * (1 - q * q) * clamp(0.5 - q * 0.6)
            rim = math.exp(-((1 - abs(q)) / 0.11) ** 2) * (0.92 if q < 0 else 0.62)
            rim += math.exp(-((1 - abs(q)) / 0.3) ** 2) * (0.22 if q < 0 else 0.12)
            val = core + (1 - core) * clamp(rim)
            # Suckers along the right side.
            k = (Y % 32) - 16
            dd = math.hypot(k, (q - 0.58) * TENDRIL_HALF)
            ring = math.exp(-((dd - 3.2) / 0.7) ** 2) * 0.3 + math.exp(-(dd / 1.6) ** 2) * 0.12
            val = val + (0.8 - val) * clamp(ring)
            img.over(i, (val, val, val), c * 0.95)
    return img.save("tendril.png")


# Four void runes, 256 x 64, white (tinted, added): angular elven glyphs, one in each 64 x 64 cell, a fine bright stroke
# and a soft glow, nothing at a cell's edges.
def rune_glyphs():
    def arc(cx, cy, r, a0, a1, n=28):
        return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)),
                 cy + r * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]

    g1 = [bezier((32, 12), (21, 22), (21, 42), (32, 52), 20), bezier((32, 12), (43, 22), (43, 42), (32, 52), 20),
          [(32, 20), (32, 44)], [(25, 30), (32, 36), (39, 30)]]
    g2 = [[(19, 16), (32, 27), (45, 16)], [(19, 28), (32, 39), (45, 28)], [(32, 39), (32, 47)], [(32, 47), (35, 50.5), (32, 54), (29, 50.5), (32, 47)]]
    g3 = [arc(32, 32, 14, 40, 320), [(24, 47), (44, 15)], [(36, 32), (46, 32)]]
    g4 = [[(13, 32), (32, 19), (51, 32), (32, 45), (13, 32)], [(32, 11), (32, 53)], arc(32, 32, 3.6, 0, 360, 24)]
    return [g1, g2, g3, g4]


def runes():
    w, h = 256, 64
    img = white(w, h)
    lines = Lines(margin=14)
    for k, g in enumerate(rune_glyphs()):
        for pts in g:
            lines.add(pts, (64 * k, 0))
    lines.build(w, h)

    def window(x, y):
        cx = x % 64
        return smoothstep(0.0, 9.0, min(cx, 64 - cx, y, 64 - y))

    strokes(img, lines, core=1.0, width=0.75, halo=0.42, spread=3.4, window=window)
    return img.save("runes.png")


# A black hole, 128 x 128, in its own colours (blended): a black disc HOLE_R in radius, a thin bright violet-white
# photon ring at its rim (brighter on its top left), a soft dark falloff outside it to nothing at the edge.
HOLE_R = 44.5


def hole():
    s = 128
    img = Image(s, s)
    c = s / 2
    for y in range(s):
        for x in range(s):
            px, py = x + 0.5 - c, y + 0.5 - c
            r = math.hypot(px, py)
            i = y * s + x
            d = r - HOLE_R
            fade = 1 - smoothstep(54.0, 63.0, r)
            if d > -1:
                img.over(i, (0.0, 0.0, 0.01), 0.75 * math.exp(-(max(d, 0) / 7.5) ** 1.5) * fade)
                img.over(i, VIOLET, 0.3 * math.exp(-(max(d, 0) / 3.0) ** 2) * fade)
            cv = cover(d)
            if cv > 0:
                q = r / HOLE_R
                img.over(i, mix((0.0, 0.0, 0.006), (0.05, 0.02, 0.10), q ** 12), cv)
            side = 0.7 + 0.3 * clamp(-(px + py) / max(r, 1e-6) * 0.7 + 0.3)
            e = math.exp(-((d - 0.3) / 0.75) ** 2) * side
            if e > 0.003:
                img.over(i, mix(VIOLET, (1.0, 0.97, 1.0), math.exp(-((d - 0.3) / 0.45) ** 2)), clamp(e))
    return img.save("hole.png")


# An accretion disk, 256 x 256, white (tinted, added), face on: nothing inside DISK_IN, bright spiralling arms of hot
# light round it, brightest at its inner edge, fading out to nothing before the image's edge.
DISK_IN = 32.0


def disk():
    s = 256
    img = white(s, s)
    c = s / 2
    turb = Noise(7901, 32, 16)
    for y in range(s):
        for x in range(s):
            px, py = x + 0.5 - c, y + 0.5 - c
            r = math.hypot(px, py)
            if r < DISK_IN - 1:
                continue
            th = math.atan2(py, px)
            lr = math.log(r / DISK_IN)
            inner = smoothstep(DISK_IN - 0.5, DISK_IN + 5.0, r)
            fall = clamp(1 - (r - DISK_IN) / (122 - DISK_IN)) ** 1.8
            base = inner * fall
            ph = 2 * (th - 3.0 * lr)
            arms = 0.9 * (0.5 + 0.5 * math.cos(ph)) ** 3 + 0.35 * (0.5 + 0.5 * math.cos(2 * ph + 1.3)) ** 6
            # Streaks follow the spiral: the noise is long along it (its phase) and short across (radius).
            u = ((th - 3.0 * lr) / TAU) * 32
            streak = 0.5 + 0.5 * turb.fbm(u, lr * 14.0, 3)
            a = base * (0.16 + arms * (0.55 + 0.6 * streak) + 0.3 * streak ** 3)
            a += 0.75 * math.exp(-((r - DISK_IN - 3.0) / 3.2) ** 2) * inner
            a *= 1 - smoothstep(118.0, 126.0, r)
            img.a[y * s + x] = clamp(a)
    return img.save("disk.png")


# A star spark, 32 x 32, white (tinted, added): a soft bright round core and a faint four-pointed twinkle.
def mote():
    s = 32
    img = white(s, s)
    c = s / 2
    for y in range(s):
        for x in range(s):
            px, py = x + 0.5 - c, y + 0.5 - c
            r = math.hypot(px, py)
            a = math.exp(-(r / 2.0) ** 2) + 0.35 * math.exp(-(r / 5.0) ** 2)
            for ax, ay in ((1, 0), (0, 1)):
                along = abs(px * ax + py * ay)
                across = abs(-px * ay + py * ax)
                fall = clamp(1 - along / 12.5) ** 1.6
                a += 0.45 * math.exp(-(across / (0.45 + 0.35 * fall)) ** 2) * fall
            a *= 1 - smoothstep(12.5, 15.0, r)
            img.a[y * s + x] = clamp(a)
    return img.save("mote.png")


# --- Controls -------------------------------------------------------------------------------------------------------

def plate(name, field, outer, rim_w=1.6, enamel=True, rim_mat=SILVER, top_col=(0.85, 0.84, 0.95), top_strength=0.45,
          inner_glow=0.0, flat=False, w=128, h=32):
    """A plate: a fine silver rim round a field (enamel or metal), lit from the top left, a thin highlight along its
    top edge. outer(x, y): the plate's signed distance (exact, so the rim's inside is outer + rim_w). flat: its look
    the same across x in its middle (a three-piece button)."""
    img = Image(w, h)
    cy = h / 2
    hh = h / 2 - 0.5

    def inner_d(x, y):
        return outer(x, y) + rim_w

    shadow(img, (0, 0, w, h), lambda x, y: cover(outer(x, y)), (0.6, 0.9), 0.6, 0.3)
    grain = Noise(8001, 32, 8)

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
                img.lighten(i, (1.0, 1.0, 1.0), g)
            if inner_glow and d < 0:
                img.lighten(i, VIOLET, inner_glow * math.exp(-(-d / 2.6) ** 2))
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
    # A pointed elven end on the left, running off the right edge (attached there); corners softened by 2.
    return sd_poly(x, y, [(4.5, 16.0), (15.0, 3.5), (150.0, 3.5), (150.0, 28.5), (15.0, 28.5)]) - 2.0


def tabs():
    img = plate("tab.png", INDIGO, tab_outer, rim_w=1.5, enamel=False, rim_mat=TARNISH, top_strength=0.5)
    img.save("tab.png")
    img = plate("tab_selected.png", VOID_ENAMEL, tab_outer, rim_w=1.5, enamel=True, rim_mat=SILVER,
                top_col=(1.0, 1.0, 1.0), top_strength=0.95, inner_glow=0.35)
    # A faint violet glow round its point, and a small gem there.
    glow_at(img, 12.0, 16.0, 4.0, 0.25, VIOLET, cut=8)
    gem(img, 12.0, 16.0, 1.8, glow=0.3, mount=True)
    img.save("tab_selected.png")


def button_outer(x, y):
    return sd_box(x, y, 64.0, 16.0, 63.6, 15.4, 5.0)


def buttons():
    plate("button.png", VOID_ENAMEL, button_outer, rim_w=1.6, enamel=True, flat=True).save("button.png")
    plate("button_plain.png", INDIGO, button_outer, rim_w=1.6, enamel=False, flat=True).save("button_plain.png")
    plate("button_danger.png", DANGER, button_outer, rim_w=1.6, enamel=True, flat=True).save("button_danger.png")


def check():
    ok = True
    ok &= check_seam("body.png", across=False)
    ok &= check_seam("body.png", across=True)
    ok &= check_seam("filigree.png", across=False)
    ok &= check_seam("arch.png", across=True)
    ok &= check_seam("trim.png", across=True)
    for name in ("crest.png", "glow.png", "mote.png", "swirl.png", "rift.png", "runes.png", "hole.png", "disk.png"):
        ok &= check_edges(name)
    ok &= check_cells("runes.png", 64)
    ok &= check_edges("curl.png", ("bottom",))
    ok &= check_edges("tendril.png", ("top", "bottom"))
    ok &= check_edges("filigree.png", ("top", "bottom"))
    ok &= check_edges("arch.png", ("left", "right", "top"))
    ok &= check_edges("trim.png", ("left", "right", "bottom"))
    ok &= check_edges("corner_tl.png", ("top", "left"))
    ok &= check_edges("corner_tr.png", ("top", "right"))
    ok &= check_edges("corner_bl.png", ("bottom", "left"))
    ok &= check_edges("corner_br.png", ("bottom", "right"))
    for name in ("button.png", "button_plain.png", "button_danger.png"):
        ok &= check_middle(name, 12, 116)
    return ok


MAKERS = [body, filigree, arch, trim, crest, glow, curl, swirl, corners, rift, tendril, runes, hole, disk, mote, tabs,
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
