#!/usr/bin/env python3
# Makes the Races - Gnome theme's art (a BetterBags Next theme): Gnomeregan and Tinker Town, the gnomes' subterranean
# techno-city of relentless tinkering. Dark blued gunmetal plates for the body, riveted at their corners; a copper pipe
# down the inner side with brass flanges, a teal valve wheel and a pressure gauge; a riveted steel bar along the top with
# brass half-cogs meshing under it; a steel trim with muted hazard stripes between brass edges; a brass cog and a blued
# steel cog with a teal-glowing hub; a crest of a cog ring, a crossed wrench and screwdriver and a pink gem; gunmetal
# tabs and teal, gunmetal and magenta-red enamel buttons edged in brass. For the open (the window assembling itself from
# springing gears and pistons): a riveted steel panel in five slats, a piston. For the close (an overengineered
# contraption folding it up until it short-circuits): an electric arc, a spark, a puff of smoke, an electric mote.
# Everything is lit from the top left; metal is drawn as height fields and shaded, so it reads as relief. Art in its own
# colours is drawn untinted; light (glow, mote, arc, spark, smoke) is white, its shape in the alpha, so the theme tints
# it. Every random source is seeded: runs are byte-identical. Standard library only. Run from the addon's root:
#   python3 tools/next_gnome.py             (everything, then the checks)
#   python3 tools/next_gnome.py body pipe   (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Gnome")

# The light: from the top left and in front (y down, as the files are).
LIGHT = (-0.55, -0.62, 0.56)
_ln = math.sqrt(sum(c * c for c in LIGHT))
LIGHT = tuple(c / _ln for c in LIGHT)
HALF = (LIGHT[0], LIGHT[1], LIGHT[2] + 1.0)
_hn = math.sqrt(sum(c * c for c in HALF))
HALF = tuple(c / _hn for c in HALF)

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


def smin(a, b, k):
    h = clamp(0.5 + 0.5 * (b - a) / k)
    return lerp(b, a, h) - k * h * (1 - h)


def cover(d, soft=1.0):
    """Coverage of a pixel by a shape whose signed distance (pixels) at its middle is d."""
    return clamp(0.5 - d / soft)


def sd_circle(x, y, cx, cy, r):
    return math.hypot(x - cx, y - cy) - r


def sd_ellipse(x, y, cx, cy, rx, ry):
    # Not exact, but close enough for shapes this round.
    px, py = (x - cx) / rx, (y - cy) / ry
    k = math.hypot(px, py)
    return (k - 1) * min(rx, ry)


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
        """Octaves at double the frequency each; repeats over the base period, since every octave's period divides
        into it (offsets are whole cells)."""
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
        """Multiplies the colour where something is already drawn (a shadow cast on it), keeping its alpha."""
        k = 1 - clamp(amount)
        self.r[i] *= k
        self.g[i] *= k
        self.b[i] *= k

    def save(self, name):
        assert self.w & (self.w - 1) == 0 and self.h & (self.h - 1) == 0, name + " is not a power of two"
        write_png(os.path.join(OUT, name), self.w, self.h, (self.r, self.g, self.b, self.a))
        print("  wrote", name, self.w, "x", self.h)
        return self


def relief(img, box, fn, material, depth=1.0, gain=1.25, spec=0.45, gloss=24, ambient=0.0, cavity=0.75, tone=None):
    """Draws a carved or cast shape: fn(x, y) at a pixel's middle gives (coverage, height, cavity); the height's slope,
    times depth, turns the surface toward or away from the light, the material's ramp gives its colour (tone(x, y) adds
    to its place on the ramp), a highlight where it faces the half vector, cavities darkened (recesses, holes)."""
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
            nx, ny, nz = -dx, -dy, 1.0
            ln = math.sqrt(nx * nx + ny * ny + 1.0)
            nx, ny, nz = nx / ln, ny / ln, nz / ln
            diff = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
            t = 0.55 + (diff - LIGHT[2]) * gain + ambient
            if tone is not None:
                t += tone(x0 - 1 + i + 0.5, y0 - 1 + j + 0.5)
            col = ramp(material, t)
            hv = max(0.0, nx * HALF[0] + ny * HALF[1] + nz * HALF[2])
            s = spec * hv ** gloss
            k = 1 - cavity * clamp(cav[n])
            col = (min(1, col[0] * k + s), min(1, col[1] * k + s), min(1, col[2] * k + s))
            img.over((y0 - 2 + j + 1) * img.w + (x0 - 1 + i), col, c)


def shadow(img, box, fn, offset=(2.0, 3.0), blur=3.0, strength=0.45, color=(0.03, 0.02, 0.01), clip=False):
    """A soft shadow of a shape (fn(x, y) its coverage) cast down and to the right, under what is drawn after; clipped,
    only on what is already drawn (a shadow cast on a strip, which must not spill past its edges)."""
    x0, y0, x1, y1 = box
    ox, oy = offset
    r = int(math.ceil(blur * 2))
    taps = [(i, j, math.exp(-(i * i + j * j) / (2 * blur * blur))) for j in range(-r, r + 1) for i in range(-r, r + 1)]
    tw = sum(t[2] for t in taps)
    X0, Y0 = max(0, int(x0 + ox - r)), max(0, int(y0 + oy - r))
    X1, Y1 = min(img.w, int(x1 + ox + r + 1)), min(img.h, int(y1 + oy + r + 1))
    # Sample the shape once on a grid, then blur.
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



def sd_chamfer(x, y, cx, cy, hw, hh, c):
    """A box with its corners cut off at 45 degrees, c pixels back along each side (an angular plaque)."""
    qx, qy = abs(x - cx), abs(y - cy)
    return max(qx - hw, qy - hh, (qx + qy - (hw + hh - c)) * 0.70710678)


def hexd(u, v):
    """A pointy-topped hexagon's distance from its middle, in its apothem's units (flat sides left and right)."""
    au, av = abs(u), abs(v)
    return max(au, 0.5 * au + 0.8660254 * av)


def hex_points(cx, cy, r):
    """A pointy-topped hexagon's corners, r out to each."""
    return [(cx + r * math.sin(math.radians(60 * k)), cy - r * math.cos(math.radians(60 * k))) for k in range(6)]


def dome(x, y, cx, cy, r, base=0.45, rise=0.45):
    """A rivet's head: coverage and height."""
    d = math.hypot(x - cx, y - cy)
    return cover(d - r), base + rise * math.sqrt(max(0.0, 1 - (d / r) ** 2)), 0.0


def rivet(img, cx, cy, r, material=None, strength=0.5, spec=0.55):
    """A rivet with its shadow, cast only on what is drawn under it."""
    material = material or STEEL
    shadow(img, (cx - r - 1, cy - r - 1, cx + r + 1, cy + r + 1), lambda x, y: cover(math.hypot(x - cx, y - cy) - r),
           (0.8 + r * 0.15, 1.0 + r * 0.2), 0.6 + r * 0.15, strength, clip=True)
    relief(img, (cx - r - 2, cy - r - 2, cx + r + 2, cy + r + 2), lambda x, y: dome(x, y, cx, cy, r), material,
           depth=r * 0.9, gain=1.2, spec=spec, gloss=22)


def hex_boss(img, cx, cy, a, material=None, ruby=0.0, top=0.45):
    """A hexagonal boss: a faceted frustum, apothem a, its flat top top of it; a ruby cabochon in it if ruby."""
    material = material or BRASS
    def shape(x, y):
        return cover((hexd(x - cx, y - cy) - a) * 1.0)

    shadow(img, (cx - a - 3, cy - a - 3, cx + a + 3, cy + a + 3), shape, (1.2 + a * 0.08, 1.6 + a * 0.1),
           1.0 + a * 0.08, 0.55, clip=True)

    def fn(x, y):
        hd = hexd(x - cx, y - cy)
        return cover(hd - a), 0.3 + 0.5 * clamp((a - hd) / (a * (1 - top))), 0.0

    relief(img, (cx - a - 3, cy - a - 3, cx + a + 3, cy + a + 3), fn, material, depth=a * 0.35, gain=1.25, spec=0.55,
           gloss=20)
    if ruby:
        relief(img, (cx - ruby - 2, cy - ruby - 2, cx + ruby + 2, cy + ruby + 2),
               lambda x, y: dome(x, y, cx, cy, ruby, 0.3, 0.6), PINK, depth=ruby * 0.8, gain=1.3, spec=0.8, gloss=30)


def periodic_dist(v, period):
    """Distance from v to the nearest multiple of period."""
    return abs(((v + period / 2) % period) - period / 2)


# --- Checks ---------------------------------------------------------------------------------------------------------

def read_back(name):
    """The alpha and luminance of a file this wrote, as rows (straight from its scanlines, filter 0)."""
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
    rows = []
    stride = w * 4 + 1
    for y in range(h):
        line = raw[y * stride + 1:(y + 1) * stride]
        rows.append([(line[x * 4] * 0.3 + line[x * 4 + 1] * 0.59 + line[x * 4 + 2] * 0.11, line[x * 4 + 3]) for x in range(w)])
    return w, h, rows


def check_seam(name, across):
    """A tiled file's last row (or column) must run on into its first no more sharply than its rows do into each other."""
    w, h, rows = read_back(name)
    if across:
        cols = [[rows[y][x] for y in range(h)] for x in range(w)]
        lines = cols
    else:
        lines = rows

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



# --- Materials ------------------------------------------------------------------------------------------------------
# Ramps from shadow to highlight (t 0..1), flat ground at about 0.55.

# The body's steel: very dark and blued, low in contrast (rescaled at the end to average BODY_MEAN).
BODY_STEEL = [(0.0, (0.03, 0.035, 0.05)), (0.3, (0.07, 0.085, 0.115)), (0.55, (0.11, 0.13, 0.17)),
              (0.8, (0.165, 0.19, 0.24)), (1.0, (0.25, 0.29, 0.35))]
BODY_MEAN = (0.11, 0.13, 0.17)
GUNMETAL = [(0.0, (0.04, 0.05, 0.07)), (0.3, (0.10, 0.12, 0.16)), (0.55, (0.20, 0.23, 0.29)), (0.8, (0.35, 0.39, 0.47)),
            (1.0, (0.68, 0.74, 0.84))]
BLUED = [(0.0, (0.03, 0.04, 0.08)), (0.3, (0.09, 0.13, 0.22)), (0.55, (0.18, 0.25, 0.38)), (0.8, (0.36, 0.46, 0.62)),
         (1.0, (0.78, 0.87, 0.97))]
STEEL = [(0.0, (0.08, 0.09, 0.10)), (0.3, (0.24, 0.25, 0.28)), (0.55, (0.45, 0.47, 0.51)), (0.8, (0.69, 0.71, 0.75)),
         (1.0, (0.94, 0.95, 0.97))]
CHROME = [(0.0, (0.10, 0.11, 0.13)), (0.3, (0.30, 0.32, 0.36)), (0.5, (0.60, 0.63, 0.68)), (0.7, (0.84, 0.86, 0.90)),
          (1.0, (1.0, 1.0, 1.0))]
COPPER = [(0.0, (0.16, 0.05, 0.02)), (0.3, (0.40, 0.15, 0.07)), (0.55, (0.66, 0.31, 0.16)), (0.8, (0.88, 0.53, 0.33)),
          (1.0, (1.0, 0.83, 0.67))]
BRASS = [(0.0, (0.16, 0.11, 0.03)), (0.3, (0.38, 0.28, 0.08)), (0.55, (0.66, 0.52, 0.20)), (0.8, (0.86, 0.74, 0.38)),
         (1.0, (1.0, 0.95, 0.72))]
TEAL = [(0.0, (0.0, 0.09, 0.10)), (0.3, (0.02, 0.28, 0.29)), (0.55, (0.07, 0.52, 0.50)), (0.8, (0.30, 0.79, 0.74)),
        (1.0, (0.78, 1.0, 0.96))]
PINK = [(0.0, (0.20, 0.0, 0.10)), (0.3, (0.50, 0.04, 0.28)), (0.55, (0.82, 0.16, 0.52)), (0.8, (0.98, 0.45, 0.75)),
        (1.0, (1.0, 0.86, 0.96))]
DANGER = [(0.0, (0.16, 0.01, 0.05)), (0.3, (0.40, 0.03, 0.12)), (0.55, (0.64, 0.08, 0.22)), (0.8, (0.85, 0.25, 0.38)),
          (1.0, (1.0, 0.66, 0.72))]
CREAM = [(0.0, (0.36, 0.33, 0.27)), (0.55, (0.90, 0.86, 0.74)), (1.0, (1.0, 0.99, 0.94))]
HAZARD = [(0.0, (0.22, 0.17, 0.04)), (0.55, (0.62, 0.50, 0.14)), (1.0, (0.88, 0.78, 0.40))]
NEEDLE = (0.82, 0.10, 0.08)
TEAL_GLOW = (0.30, 0.95, 0.85)
PINK_GLOW = (1.0, 0.35, 0.70)
SHADE = (0.01, 0.015, 0.03)


# --- Gnomish shapes -------------------------------------------------------------------------------------------------

def sd_gear(x, y, cx, cy, root, out, n, phase=0.0, duty=0.42, taper=0.10):
    """A cog's signed distance (pixels, roughly): n teeth from root out to out, a tooth centred where the angle (from
    +x, y down) times n over a turn, plus phase, is a half; each tooth duty of its pitch wide at its root, its flanks
    taper of the pitch. Also returns how far up its tooth the edge there is (0 in a gap, 1 on a tooth's top)."""
    dx, dy = x - cx, y - cy
    r = math.hypot(dx, dy)
    t = (math.atan2(dy, dx) / (2 * math.pi) * n + phase) % 1.0
    u = abs(t - 0.5)
    p = clamp((duty / 2 - u) / taper + 0.5)
    edge = root + (out - root) * p
    d = r - edge
    if 0 < p < 1 and r > 1:
        slope = (out - root) / (taper * 2 * math.pi * r / n)
        d /= math.sqrt(1 + slope * slope)
    return d, p


def spokes_d(x, y, cx, cy, n, hw, rot=-90.0):
    """Distance outside the nearest of n straight spokes (half width hw) running out from the middle."""
    dx, dy = x - cx, y - cy
    best = 1e9
    for k in range(n):
        a = math.radians(rot + 360.0 * k / n)
        ux, uy = math.cos(a), math.sin(a)
        along = dx * ux + dy * uy
        across = abs(-dx * uy + dy * ux)
        d = across - hw if along > 0 else math.hypot(dx, dy) - hw
        best = min(best, d)
    return best


def gem(img, cx, cy, r, glow=0.0):
    """A pink faceted gem in a brass bezel; glow lights a halo round it."""
    if glow:
        for y in range(max(0, int(cy - r * 3)), min(img.h, int(cy + r * 3) + 1)):
            for x in range(max(0, int(cx - r * 3)), min(img.w, int(cx + r * 3) + 1)):
                d = math.hypot(x + 0.5 - cx, y + 0.5 - cy) / r
                g = glow * math.exp(-(d / 1.4) ** 2)
                if g > 0.004:
                    img.over(y * img.w + x, PINK_GLOW, g)
    rb = r + max(1.2, r * 0.3)
    shadow(img, (cx - rb - 2, cy - rb - 2, cx + rb + 2, cy + rb + 2),
           lambda x, y: cover(math.hypot(x - cx, y - cy) - rb), (0.8, 1.2), 0.8, 0.6, clip=True)
    relief(img, (cx - rb - 2, cy - rb - 2, cx + rb + 2, cy + rb + 2),
           lambda x, y: (cover(math.hypot(x - cx, y - cy) - rb), 0.3 + 0.25 * clamp((rb - math.hypot(x - cx, y - cy)) / 1.5), 0.0),
           BRASS, depth=2.5, gain=1.2, spec=0.6, gloss=20)

    def facets(x, y):
        u, v = (x - cx) / r, (y - cy) / r
        hd = hexd(v, u)
        rd = math.hypot(u, v)
        table = 0.45
        hh = 0.75 - 0.5 * clamp((hd - table) / (1 - table)) if hd > table else 0.75
        return cover((rd - 1) * r), hh, 0.0

    relief(img, (cx - r - 2, cy - r - 2, cx + r + 2, cy + r + 2), facets, PINK, depth=r * 0.9, gain=1.35, spec=0.9,
           gloss=34, ambient=0.05)


def gauge(img, cx, cy, r, angle=-40.0):
    """A small round pressure gauge: a brass bezel, a cream face with ticks, a red needle (angle degrees from up,
    clockwise), a glint on its glass."""
    rb = r
    rf = r * 0.74
    shadow(img, (cx - r - 3, cy - r - 3, cx + r + 4, cy + r + 4), lambda x, y: cover(math.hypot(x - cx, y - cy) - rb),
           (1.0, 1.5), 1.2, 0.55, clip=False)

    def bezel(x, y):
        d = math.hypot(x - cx, y - cy)
        k = (rb - d) / (rb - rf)
        return cover(d - rb), 0.3 + 0.35 * math.sin(clamp(k) * math.pi), 0.0

    relief(img, (cx - r - 2, cy - r - 2, cx + r + 2, cy + r + 2), bezel, BRASS, depth=r * 0.35, gain=1.25, spec=0.6,
           gloss=22)

    def face(x, y):
        d = math.hypot(x - cx, y - cy)
        a = math.atan2(x - cx, -(y - cy))
        tick = 0.0
        if rf * 0.62 < d < rf * 0.92 and abs(a) < math.radians(130):
            ph = (math.degrees(a) + 130) / 26.0
            tick = clamp(1 - abs(ph - round(ph)) * 26.0 * d * math.pi / 180 / 0.5)
        lip = clamp(1 - (rf - d) / 2.0)
        return cover(d - rf), 0.4, max(0.75 * tick, 0.35 * lip * (1 if (x - cx) + (y - cy) < 0 else 0.4))

    relief(img, (cx - r, cy - r, cx + r, cy + r), face, CREAM, depth=1, gain=1.0, spec=0.0, cavity=0.8)
    # The red zone on the dial's right.
    for y in range(int(cy - r), int(cy + r) + 1):
        for x in range(int(cx - r), int(cx + r) + 1):
            px, py = x + 0.5, y + 0.5
            d = math.hypot(px - cx, py - cy)
            a = math.degrees(math.atan2(px - cx, -(py - cy)))
            if 80 < a < 130 and rf * 0.86 < d < rf * 0.98 and 0 <= x < img.w and 0 <= y < img.h:
                img.over(y * img.w + x, NEEDLE, 0.8 * clamp(min(d - rf * 0.86, rf * 0.98 - d) * 2))
    ang = math.radians(angle)
    tx, ty = cx + math.sin(ang) * rf * 0.82, cy - math.cos(ang) * rf * 0.82
    for y in range(int(cy - r), int(cy + r) + 1):
        for x in range(int(cx - r), int(cx + r) + 1):
            if not (0 <= x < img.w and 0 <= y < img.h):
                continue
            px, py = x + 0.5, y + 0.5
            dn = sd_segment(px, py, cx, cy, tx, ty) - max(0.35, r * 0.05)
            img.over(y * img.w + x, NEEDLE, cover(dn, 0.8))
            # The glass's glint, a soft crescent at its top left.
            gl = math.hypot(px - (cx - rf * 0.3), py - (cy - rf * 0.35)) / (rf * 0.5)
            if math.hypot(px - cx, py - cy) < rf:
                img.over(y * img.w + x, (1, 1, 1), 0.22 * math.exp(-gl * gl * 2.2))
    relief(img, (cx - 3, cy - 3, cx + 3, cy + 3), lambda x, y: dome(x, y, cx, cy, max(1.0, r * 0.13)), BRASS,
           depth=1.5, spec=0.6)


def cog(img, cx, cy, root, out, n, material, phase=0.0, window=None, holes=None, hub=None, bore=0.0, duty=0.42,
        taper=0.10, depth=4.0, shadow_=(2.0, 3.0, 2.2, 0.5), clip=False, tone=None, groove=True, spec=0.55, bevel=3.0):
    """A cog drawn in relief: its teeth and rim bevelled, windows (inner, outer, spokes, spoke half width) cut
    through it between spokes, round holes ((r, hole radius, count)) cut through it, a raised hub (radius) and a bore."""

    def sd(x, y):
        d, _ = sd_gear(x, y, cx, cy, root, out, n, phase, duty, taper)
        if window:
            wi, wo, ns, hw = window
            r = math.hypot(x - cx, y - cy)
            wd = max(r - wo, wi - r, -spokes_d(x, y, cx, cy, ns, hw))
            d = max(d, -(wd + 0.0))
        if holes:
            hr, hs, hn = holes
            for k in range(hn):
                a = math.radians(-90 + 360.0 * k / hn + 180.0 / hn)
                d = max(d, -sd_circle(x, y, cx + hr * math.cos(a), cy + hr * math.sin(a), hs))
        if bore:
            d = max(d, bore - math.hypot(x - cx, y - cy))
        return d

    box = (cx - out - 2, cy - out - 2, cx + out + 2, cy + out + 2)
    if shadow_:
        ox, oy, bl, st = shadow_
        shadow(img, (box[0], box[1], box[2], box[3]), lambda x, y: cover(sd(x, y)), (ox, oy), bl, st, clip=clip)

    def fn(x, y):
        d = sd(x, y)
        if d > 1:
            return 0.0, 0.0, 0.0
        r = math.hypot(x - cx, y - cy)
        hh = 0.25 + 0.35 * clamp(-d / bevel)
        cav = 0.0
        if groove:
            g = abs(r - (root - bevel * 1.5)) - 0.5
            hh -= 0.08 * cover(g)
            cav = 0.45 * cover(g)
        if hub:
            hh += 0.12 * cover(r - hub, 2.0)
            cav = max(cav, 0.35 * math.exp(-((r - hub - 0.6) / 0.7) ** 2))
        return cover(d), hh, cav

    relief(img, box, fn, material, depth=depth, gain=1.25, spec=spec, gloss=20, tone=tone)


# --- Resting art ----------------------------------------------------------------------------------------------------

# The body, 256 x 256, opaque, tiled at its own size: dark blued gunmetal in plates of 128 (seams at 64 and 192, so
# none falls on the file's edge), each a shade of its own,
# their seams faint (a groove, its lower lip lit), a small faint rivet in from each plate's corners, a very subtle
# brushed grain across. Rescaled at the end to average BODY_MEAN, so light text reads on it.
PANEL = 128


def body():
    s = 256
    brush = Noise(1101, 8, 256)
    cloud = Noise(1102, 4, 4)
    fine = Noise(1103, 128, 128)
    tones = [[0.012, -0.018], [-0.01, 0.02]]
    img = Image(s, s)
    ri = 8.0

    def fn(x, y):
        xm, ym = (x + PANEL / 2) % PANEL, (y + PANEL / 2) % PANEL
        de = min(xm, PANEL - xm, ym, PANEL - ym)
        hh = 0.5 - 0.06 * smoothstep(2.2, 0.3, de)
        cav = 0.35 * smoothstep(1.2, 0.2, de)
        for rx in (ri, PANEL - ri):
            for ry in (ri, PANEL - ri):
                d = math.hypot(xm - rx, ym - ry)
                if d < 2.6:
                    hh += 0.07 * math.sqrt(max(0.0, 1 - (d / 2.2) ** 2))
                    cav = max(cav, 0.25 * math.exp(-((d - 2.3) / 0.45) ** 2))
        return 1.0, hh, cav

    def tone(x, y):
        px, py = int((x + PANEL / 2) // PANEL) % 2, int((y + PANEL / 2) // PANEL) % 2
        return (tones[py][px] + 0.016 * brush.fbm(x / 32, y, 2) + 0.02 * cloud.fbm(x / 64, y / 64, 2)
                + 0.008 * fine.at(x / 2, y / 2))

    relief(img, (0, 0, s, s), fn, BODY_STEEL, depth=6, gain=0.9, spec=0.06, gloss=10, cavity=0.6, tone=tone)
    n = s * s
    mean = (sum(img.r) / n, sum(img.g) / n, sum(img.b) / n)
    k = [BODY_MEAN[c] / mean[c] for c in range(3)]
    img.r = [v * k[0] for v in img.r]
    img.g = [v * k[1] for v in img.g]
    img.b = [v * k[2] for v in img.b]
    print("  body mean RGB (%.3f, %.3f, %.3f), before rescale (%.3f, %.3f, %.3f)" % (
        sum(img.r) / n, sum(img.g) / n, sum(img.b) / n, mean[0], mean[1], mean[2]))
    return img.save("body.png")


# The pipe, 32 x 256, repeating down the bag's inner side: a copper pipe (PIPE_HALF either side of the middle) with a
# brass flange every 128 (at 0, across the seam, and 128), a teal valve wheel at VALVE_Y and a pressure gauge at
# GAUGE_Y. Clear beside it but for its fittings and their shadows.
PIPE_W, PIPE_H, PIPE_HALF = 32, 256, 7.5
FLANGES = (0, 128, 256)
VALVE_Y, GAUGE_Y = 64, 192


def pipe():
    w, h = PIPE_W, PIPE_H
    img = Image(w, h)
    cx = w / 2
    patina = Noise(1201, 4, 32)
    fine = Noise(1202, 8, 64)

    def flange_d(x, y):
        return min(sd_box(x, y, cx, fy, 11.5, 4.2, 1.2) for fy in FLANGES)

    def pipe_cov(x, y):
        return clamp(PIPE_HALF + 0.5 - abs(x - cx))

    shadow(img, (0, 0, w, h), lambda x, y: max(pipe_cov(x, y), cover(flange_d(x, y))), (1.6, 0.0), 1.4, 0.45)

    def pipe_fn(x, y):
        v = clamp((x - cx) / (PIPE_HALF + 0.5), -1, 1)
        hh = 0.55 * math.sqrt(max(0.0, 1 - v * v))
        # A soldered collar each side of every flange.
        col = min(periodic_dist(y - 7.5, 128), periodic_dist(y + 7.5, 128))
        hh += 0.05 * cover(col - 1.2)
        return pipe_cov(x, y), hh, 0.0

    relief(img, (0, 0, w, h), pipe_fn, COPPER, depth=8, gain=1.15, spec=0.55, gloss=20,
           tone=lambda x, y: 0.05 * fine.fbm(x / 4, y / 4, 2) - 0.03)
    # A faint verdigris along the pipe, teal in its low places.
    for y in range(h):
        for x in range(w):
            if abs(x + 0.5 - cx) < PIPE_HALF:
                g = 0.18 * smoothstep(0.25, 0.8, patina.fbm(x / 8, y / 8, 3))
                if g > 0.003:
                    img.over(y * w + x, (0.25, 0.55, 0.48), g * img.a[y * w + x])

    def flange(x, y):
        d = flange_d(x, y)
        return cover(d), 0.25 + 0.35 * clamp(-d / 2.0), 0.0

    shadow(img, (0, 0, w, h), lambda x, y: cover(flange_d(x, y)), (0.8, 1.6), 1.0, 0.6, clip=True)
    relief(img, (0, 0, w, h), flange, BRASS, depth=3.5, gain=1.25, spec=0.6, gloss=20)
    for fy in FLANGES:
        for bx in (cx - 8.0, cx + 8.0):
            rivet(img, bx, fy, 1.7, STEEL, spec=0.6)

    # The valve wheel: a teal-painted ring, four spokes, a brass hub, on a short brass stem.
    vr, vi = 11.5, 8.5

    def wheel_d(x, y):
        r = math.hypot(x - cx, y - VALVE_Y)
        ring = max(r - vr, vi - r)
        sp = max(spokes_d(x, y, cx, VALVE_Y, 4, 1.3, rot=-45), r - vi - 0.5)
        return min(ring, sp)

    shadow(img, (cx - 15, VALVE_Y - 15, cx + 15, VALVE_Y + 15), lambda x, y: cover(wheel_d(x, y)), (1.5, 2.2), 1.3,
           0.6)

    def wheel(x, y):
        r = math.hypot(x - cx, y - VALVE_Y)
        d = wheel_d(x, y)
        if r > vi - 0.5:
            hh = 0.3 + 0.3 * math.sqrt(max(0.0, 1 - ((r - (vr + vi) / 2) / ((vr - vi) / 2 + 0.5)) ** 2))
        else:
            hh = 0.3 + 0.2 * clamp(-d / 1.3)
        # Knobs on the rim between the spokes.
        return cover(d), hh, 0.0

    relief(img, (cx - 14, VALVE_Y - 14, cx + 14, VALVE_Y + 14), wheel, TEAL, depth=3.5, gain=1.3, spec=0.65, gloss=26)
    for k in range(4):
        a = math.radians(360 * k / 4)
        rivet(img, cx + math.cos(a) * (vr - 1.5), VALVE_Y + math.sin(a) * (vr - 1.5), 1.6, TEAL, strength=0.3, spec=0.7)
    hex_boss(img, cx, VALVE_Y, 3.6, BRASS, top=0.4)

    # The gauge on a brass tee.
    def tee(x, y):
        d = sd_box(x, y, cx, GAUGE_Y, PIPE_HALF + 2.2, 13.0, 2.0)
        return cover(d), 0.3 + 0.3 * clamp(-d / 2.0), 0.0

    shadow(img, (0, GAUGE_Y - 18, w, GAUGE_Y + 18), lambda x, y: tee(x, y)[0], (0.8, 1.5), 1.0, 0.55, clip=True)
    relief(img, (0, GAUGE_Y - 16, w, GAUGE_Y + 16), tee, BRASS, depth=3, gain=1.2, spec=0.55, gloss=20)
    gauge(img, cx, GAUGE_Y, 11.0, angle=35)
    return img.save("pipe.png")


# The rail along the top, 128 x 32, repeating along: brass cogs meshing in a row, their middles at RAIL_COG_Y (big ones
# at 0, 64, 128, small at 32, 96; solid, a groove inside their teeth), half hidden behind a riveted blued steel bar over the top RAIL_BAR rows. Clear below
# the cogs.
RAIL_BAR, RAIL_COG_Y = 12, 9
BIG_COG = (16.0, 19.0, 12, 0.5)      # root, out, teeth, phase (a tooth toward each neighbour)
SMALL_COG = (12.0, 15.0, 10, 0.0)    # a gap toward each neighbour


def rail():
    w, h = 128, 32
    img = Image(w, h)
    grain = Noise(1301, 16, 4)
    cy = RAIL_COG_Y
    for cx, spec_ in ((32, SMALL_COG), (96, SMALL_COG), (0, BIG_COG), (64, BIG_COG), (128, BIG_COG)):
        root, out, n, ph = spec_
        big = spec_ is BIG_COG
        cog(img, cx, cy, root, out, n, BRASS, phase=ph, duty=0.46, taper=0.12,
            hub=4.5, depth=2.2, groove=True, bevel=1.6,
            shadow_=(1.0, 1.6, 1.0, 0.45), spec=0.6,
            tone=(lambda x, y: -0.06) if not big else None)

    def bar(x, y):
        if y > RAIL_BAR + 1:
            return 0.0, 0.0, 0.0
        c = clamp(RAIL_BAR + 0.5 - y)
        t = y / RAIL_BAR
        hh = 0.42 + 0.06 * math.sin(clamp(t) * math.pi) - 0.18 * smoothstep(0.72, 1.0, t)
        cav = 0.5 * math.exp(-((y - 2.2) / 0.5) ** 2)
        return c, hh - 0.05 * math.exp(-((y - 2.2) / 0.5) ** 2), cav

    # The bar's shadow on the cogs.
    for y in range(RAIL_BAR, RAIL_BAR + 4):
        for x in range(w):
            i = y * w + x
            if img.a[i] > 0:
                img.darken(i, 0.5 * (1 - (y - RAIL_BAR + 0.5) / 4))
    relief(img, (0, 0, w, RAIL_BAR + 2), bar, BLUED, depth=3, gain=1.1, spec=0.4, gloss=18,
           tone=lambda x, y: 0.03 * grain.fbm(x / 8, y / 8, 2) - 0.1)
    for k in range(-1, 5):
        rivet(img, 16 + 32 * k, 6.5, 2.0, BRASS, spec=0.65)
    return img.save("rail.png")


# The trim, 128 x 16, repeating along: a steel strip painted with muted hazard stripes (worn), a brass bead along each
# edge.
def trim():
    w, h = 128, 16
    img = Image(w, h)
    grain = Noise(1401, 32, 4)
    wear = Noise(1402, 16, 4)

    relief(img, (0, 0, w, h), lambda x, y: (1.0, 0.4, 0.0), GUNMETAL, depth=2, gain=1.0, spec=0.15,
           tone=lambda x, y: 0.03 * grain.fbm(x / 6, y / 3, 2) - 0.12)

    def paint(x, y):
        if y < 3.0 or y > 13.0:
            return 0.0, 0.0, 0.0
        ph = ((x + y) % 16.0)
        d = min(abs(ph - 4.0), abs(ph - 20.0), abs(ph + 12.0)) - 4.0
        c = cover(d * 0.70710678 * 1.6) * clamp(y - 3.0) * clamp(13.0 - y)
        c *= 0.55 + 0.25 * clamp(0.5 + wear.fbm(x / 4, y / 2, 2))
        return c, 0.42, 0.0

    relief(img, (0, 0, w, h), paint, HAZARD, depth=2, gain=1.0, spec=0.1, tone=lambda x, y: -0.12)

    def bead(x, y):
        for ey in (1.5, h - 1.5):
            a = abs(y - ey)
            if a < 2.2:
                return clamp(2.0 - a + 0.5), 0.3 + 0.35 * math.sqrt(max(0.0, 1 - (a / 2.0) ** 2)), 0.0
        return 0.0, 0.0, 0.0

    for y in range(h):
        for x in range(w):
            g = 0.45 * max(math.exp(-((y + 0.5 - 3.6) / 0.7) ** 2), 0.6 * math.exp(-((y + 0.5 - 12.6) / 0.7) ** 2))
            img.darken(y * w + x, g)
    relief(img, (0, 0, w, h), bead, BRASS, depth=3, gain=1.2, spec=0.6, gloss=20)
    return img.save("trim.png")


# The brass cog, 128 x 128: GEAR_TEETH teeth from GEAR_ROOT out to GEAR_OUT round GEAR_C, five spokes through windows
# between them, a raised hub with a steel hex nut; a soft shadow. Nothing reaches its edges.
GEAR_C, GEAR_ROOT, GEAR_OUT, GEAR_TEETH = 62.0, 46.0, 54.0, 12


def gear():
    s = 128
    img = Image(s, s)
    c = GEAR_C
    grain = Noise(1501, 16, 16)
    cog(img, c, c, GEAR_ROOT, GEAR_OUT, GEAR_TEETH, BRASS, phase=0.25, window=(17.0, 36.0, 5, 4.5), hub=14.0,
        depth=5, shadow_=(2.0, 3.0, 2.0, 0.5), tone=lambda x, y: 0.03 * grain.fbm(x / 6, y / 6, 2))
    hex_boss(img, c, c, 8.0, STEEL, top=0.5)
    relief(img, (c - 5, c - 5, c + 5, c + 5),
           lambda x, y: (cover(math.hypot(x - c, y - c) - 3.0), 0.3 - 0.15 * clamp((3 - math.hypot(x - c, y - c)) / 2),
                         0.7), STEEL, depth=2, spec=0.2)
    for k in range(5):
        a = math.radians(-90 + 72 * k + 36)
        rivet(img, c + math.cos(a) * 40.5, c + math.sin(a) * 40.5, 1.8, BRASS, spec=0.65)
    return img.save("gear.png")


# The steel cog, 128 x 128: STEEL_TEETH chunky teeth from STEEL_ROOT to STEEL_OUT, blued, four round lightening holes, a
# steel collar round a teal-glowing hub. Nothing reaches its edges.
STEEL_ROOT, STEEL_OUT, STEEL_TEETH = 42.0, 54.0, 8


def gear_steel():
    s = 128
    img = Image(s, s)
    c = GEAR_C
    grain = Noise(1601, 16, 16)
    cog(img, c, c, STEEL_ROOT, STEEL_OUT, STEEL_TEETH, BLUED, phase=0.25, duty=0.5, taper=0.09,
        holes=(27.0, 7.0, 4), hub=17.0, depth=5, shadow_=(2.0, 3.0, 2.0, 0.5),
        tone=lambda x, y: 0.03 * grain.fbm(x / 6, y / 6, 2))
    # The hub's glow, then the glowing core, then a collar round it.
    for y in range(s):
        for x in range(s):
            d = math.hypot(x + 0.5 - c, y + 0.5 - c)
            g = 0.55 * math.exp(-((d - 8) / 7.0) ** 2) * (d < 19)
            if g > 0.004:
                img.over(y * s + x, TEAL_GLOW, g)
    relief(img, (c - 12, c - 12, c + 12, c + 12), lambda x, y: dome(x, y, c, c, 9.5, 0.35, 0.4), TEAL, depth=6,
           gain=1.0, spec=0.9, gloss=30, ambient=0.25)

    def collar(x, y):
        r = math.hypot(x - c, y - c)
        k = (r - 9.5) / 4.5
        return cover(max(r - 14.0, 9.5 - r)), 0.3 + 0.3 * math.sin(clamp(k) * math.pi), 0.0

    relief(img, (c - 16, c - 16, c + 16, c + 16), collar, STEEL, depth=3, gain=1.25, spec=0.7, gloss=24)
    for k in range(4):
        a = math.radians(-45 + 90 * k)
        rivet(img, c + math.cos(a) * 11.8, c + math.sin(a) * 11.8, 1.3, STEEL, spec=0.7)
    return img.save("gear_steel.png")


# The crest, 128 x 128: a brass cog ring round a disc of blued steel; over it a steel wrench (its open jaw at the top
# right, a ring at the bottom left) crossed with a screwdriver (a teal handle at the bottom right, its chrome blade to
# the top left); a pink gem at the middle in a brass bezel. Nothing reaches its edges.
CREST_C = 63.0


def crest():
    s = 128
    img = Image(s, s)
    c = CREST_C
    grain = Noise(1701, 16, 16)

    def disc(x, y):
        d = math.hypot(x - c, y - c) - 40.0
        return cover(d), 0.35 - 0.1 * clamp(-d / 30), 0.0

    shadow(img, (0, 0, s, s), lambda x, y: cover(min(sd_gear(x, y, c, c, 47, 55, 12, 0.25)[0],
                                                     math.hypot(x - c, y - c) - 40)), (2.0, 3.0), 2.2, 0.5)
    relief(img, (c - 42, c - 42, c + 42, c + 42), disc, BLUED, depth=3, gain=1.0, spec=0.2, gloss=10,
           tone=lambda x, y: 0.03 * grain.fbm(x / 4, y / 4, 2) - 0.1 + 0.08 * clamp(1 - math.hypot(x - c + 15, y - c + 15) / 45))
    cog(img, c, c, 47.0, 55.0, 12, BRASS, phase=0.25, bore=39.0, depth=4.5, shadow_=None,
        groove=True)
    for k in range(6):
        a = math.radians(-90 + 60 * k + 30)
        rivet(img, c + math.cos(a) * 43.5, c + math.sin(a) * 43.5, 1.7, STEEL, spec=0.6)

    # The screwdriver, from the top left (tip) to the bottom right (handle).
    tip, hilt, end = (27.0, 27.0), (75.0, 75.0), (100.0, 100.0)
    ux, uy = 0.70710678, 0.70710678

    def sd_frame(x, y, ox, oy):
        px, py = x - ox, y - oy
        return px * ux + py * uy, -px * uy + py * ux

    def blade(x, y):
        along, across = sd_frame(x, y, *tip)
        L = (hilt[0] - tip[0]) * 1.41421356
        hw = 2.4 if along > 7 else 1.0 + 1.4 * clamp(along / 7)
        d = max(abs(across) - hw, -along, along - L - 2)
        return d, across / 2.4

    def handle(x, y):
        along, across = sd_frame(x, y, *hilt)
        L = (end[0] - hilt[0]) * 1.41421356
        hw = 5.5 - 1.2 * smoothstep(L - 6, L, along) + 1.0 * smoothstep(0, 4, along) - 1.0
        d = max(abs(across) - hw, -along, along - L)
        return d, across, along

    # The wrench, from its ring (bottom left) to its jaw (top right).
    ring_c, jaw_c = (31.0, 95.0), (96.0, 30.0)

    def wrench(x, y):
        dshaft = sd_segment(x, y, ring_c[0], ring_c[1], jaw_c[0], jaw_c[1]) - 4.2
        dring = max(sd_circle(x, y, ring_c[0], ring_c[1], 9.5), -sd_circle(x, y, ring_c[0], ring_c[1], 4.6))
        dshaft = max(dshaft, -sd_circle(x, y, ring_c[0], ring_c[1], 4.6))
        # The jaw: a disc with a slot cut out along the wrench, opening away from the shaft.
        jx, jy = x - jaw_c[0], y - jaw_c[1]
        vx, vy = 0.70710678, -0.70710678
        along = jx * vx + jy * vy
        across = -jx * vy + jy * vx
        slot = max(abs(across) - 4.6, -(along + 1.0))
        djaw = max(sd_circle(x, y, jaw_c[0], jaw_c[1], 11.5), -slot)
        dshaft = max(dshaft, -slot)
        return min(dshaft, dring, djaw)

    def tools_cov(x, y):
        return max(cover(blade(x, y)[0]), cover(handle(x, y)[0]), cover(wrench(x, y)))

    shadow(img, (12, 12, 116, 116), tools_cov, (1.6, 2.4), 1.6, 0.6, clip=True)

    def blade_fn(x, y):
        d, a = blade(x, y)
        return cover(d), 0.3 + 0.3 * math.sqrt(max(0.0, 1 - min(1.0, a * a))), 0.0

    relief(img, (12, 12, 80, 80), blade_fn, CHROME, depth=3.5, gain=1.25, spec=0.8, gloss=30)

    def handle_fn(x, y):
        d, across, along = handle(x, y)
        flute = 0.07 * math.cos(across * 2.2) if abs(across) < 4 else 0.0
        ferrule = along < 4.5
        return cover(d) * (0 if ferrule else 1), 0.3 + 0.35 * clamp(-d / 3) + flute, 0.0

    def ferrule_fn(x, y):
        d, across, along = handle(x, y)
        return cover(d) * clamp(4.5 - along), 0.3 + 0.35 * clamp(-d / 2.5), 0.0

    relief(img, (60, 60, 110, 110), handle_fn, TEAL, depth=4, gain=1.25, spec=0.7, gloss=26)
    relief(img, (60, 60, 110, 110), ferrule_fn, BRASS, depth=3.5, gain=1.25, spec=0.6, gloss=20)

    def wrench_fn(x, y):
        d = wrench(x, y)
        cav = 0.0
        # An engraved line down the shaft.
        ds = sd_segment(x, y, ring_c[0] + 9, ring_c[1] - 9, jaw_c[0] - 13, jaw_c[1] + 13) - 0.5
        return cover(d), 0.3 + 0.3 * clamp(-d / 2.5) - 0.06 * cover(ds), max(cav, 0.4 * cover(ds))

    relief(img, (12, 12, 116, 116), wrench_fn, STEEL, depth=4, gain=1.25, spec=0.65, gloss=24)
    gem(img, c, c, 8.0, glow=0.0)
    return img.save("crest.png")


# A soft round glow, 128 x 128, white (its shape in the alpha; tinted, added). It fades to nothing well before its edges.
def glow():
    s = 128
    img = Image(s, s, (1.0, 1.0, 1.0, 0.0))
    c = s / 2
    for y in range(s):
        for x in range(s):
            r = math.hypot(x + 0.5 - c, y + 0.5 - c) / c
            a = (math.exp(-(r / 0.42) ** 2) * 0.85 + 0.15 * math.exp(-(r / 0.16) ** 2)) * (1 - smoothstep(0.82, 0.98, r))
            img.over(y * s + x, (1, 1, 1), clamp(a))
    return img.save("glow.png")


def plaque(w, h, name, field, edge_w=3.0, radius=6.0, tone_shift=0.0, edge_shift=0.0, glow_=0.0, gem_x=0.0,
           rivet_x=6.5, enamel=False, rivet_mat=None):
    """A plaque: rounded corners, a raised brass edge round a field (gunmetal or enamel), lit from the top left, a
    rivet at each end (in its 12-unit end caps); glow_ lights its field teal from inside (a chosen tab); gem_x sets a
    lit pink gem at that x in place of the left rivet."""
    img = Image(w, h)
    cx, cy = w / 2, h / 2
    hw, hh = w / 2 - 0.3, h / 2 - 0.3
    grain = Noise(1801, 32, 8)

    def edge(x, y):
        d = sd_box(x, y, cx, cy, hw, hh, radius)
        if d > 0.5 or d < -edge_w - 0.5:
            return 0.0, 0.0, 0.0
        t = -d
        k = edge_w * 0.45
        return cover(d) * clamp(edge_w + 0.5 + d), 0.2 + 0.3 * min(clamp(t / k), clamp((edge_w - t) / k)), 0.0

    def inner(x, y):
        d = sd_box(x, y, cx, cy, hw - edge_w + 0.5, hh - edge_w + 0.5, max(1.0, radius - edge_w * 0.6))
        dome_ = 0.12 * clamp(-d / 5) if enamel else -0.1 * smoothstep(0, 6, -d)
        return cover(d), 0.3 + dome_, 0.0

    def tone(x, y):
        return tone_shift - 0.1 * (y - cy) / hh + (0.0 if enamel else 0.025 * grain.fbm(x / 6, y / 4, 2))

    relief(img, (0, 0, w, h), inner, field, depth=3 if enamel else 2, gain=1.0, spec=0.55 if enamel else 0.15,
           gloss=26 if enamel else 10, tone=tone)
    if glow_:
        for y in range(h):
            for x in range(w):
                u = (x + 0.5 - cx) / (hw * 0.9)
                v = (y + 0.5 - cy) / (hh * 0.9)
                g = glow_ * math.exp(-(u * u * 1.4 + v * v * 1.8)) * clamp(
                    -sd_box(x + 0.5, y + 0.5, cx, cy, hw - edge_w, hh - edge_w, radius) / 3)
                if g > 0.003:
                    img.over(y * w + x, TEAL_GLOW, g)
    # The edge's shadow inside the field.
    for y in range(h):
        for x in range(w):
            d = -sd_box(x + 0.5, y + 0.5, cx, cy, hw - edge_w, hh - edge_w, max(1.0, radius - edge_w * 0.6))
            if 0 < d < 3:
                img.darken(y * w + x, 0.35 * (1 - d / 3) * (0.5 + 0.5 * clamp(1 - (y - cy + hh) / 8)))
    relief(img, (0, 0, w, h), edge, BRASS, depth=3, gain=1.2, spec=0.6, gloss=20, tone=lambda x, y: edge_shift)
    if rivet_x:
        for rx in (rivet_x, w - rivet_x):
            if gem_x and rx < cx:
                continue
            rivet(img, rx, cy, 2.0, rivet_mat or BRASS, spec=0.65)
    if gem_x:
        gem(img, gem_x, cy, 3.4, glow=0.55)
    return img.save(name)


def tabs():
    plaque(128, 32, "tab.png", GUNMETAL, 2.6, 6, tone_shift=-0.08, rivet_x=7.5)
    plaque(128, 32, "tab_selected.png", GUNMETAL, 3.0, 6, tone_shift=0.0, edge_shift=0.1, glow_=0.42, gem_x=9.5,
           rivet_x=7.5)


def buttons():
    plaque(128, 32, "button.png", TEAL, 3.0, 6, tone_shift=-0.08, rivet_x=6.5, enamel=True)
    plaque(128, 32, "button_plain.png", GUNMETAL, 3.0, 6, tone_shift=0.0, rivet_x=6.5)
    plaque(128, 32, "button_danger.png", DANGER, 3.0, 6, tone_shift=-0.05, rivet_x=6.5, enamel=True)


# An electric mote, 32 x 32, white (tinted, added): a bright core, four thin crackling points. Nothing reaches its edges.
def mote():
    s = 32
    img = Image(s, s, (1.0, 1.0, 1.0, 0.0))
    c = s / 2
    crackle = Noise(1901, 16, 16)
    for y in range(s):
        for x in range(s):
            px, py = x + 0.5 - c, y + 0.5 - c
            r = math.hypot(px, py)
            a = math.exp(-(r / 2.2) ** 2) + 0.45 * math.exp(-(r / 5.0) ** 2)
            for k, (ax, ay) in enumerate(((1, 0), (0, 1), (-1, 0), (0, -1))):
                along = px * ax + py * ay
                if along <= 0:
                    continue
                across = -px * ay + py * ax
                across -= 1.1 * crackle.at(along / 2.5 + k * 3, k * 5.0) * clamp(along / 4)
                L = 14.0 if k % 2 == 0 else 12.0
                fall = clamp(1 - along / L) ** 1.1
                a += (math.exp(-(across / (0.6 + 0.3 * fall)) ** 2) + 0.3 * math.exp(-(across / 2.2) ** 2)) * fall
            a *= 1 - smoothstep(13.5, 15.5, r)
            img.over(y * s + x, (1, 1, 1), clamp(a))
    return img.save("mote.png")


# --- The open: the window assembles itself --------------------------------------------------------------------------

# The panel, 256 x 512, opaque, in its own colours: five steel slats (rows SLATS[k] to SLATS[k + 1]), each its own
# tone, a dark seam between them, rivets along each slat's top and bottom; marks on some: a hazard-striped stencil, a
# small gauge, a teal arrow, a pink cog stencil, a brass name plate.
SLATS = (0, 102, 205, 307, 410, 512)
SLAT_TONES = (0.03, -0.03, 0.05, -0.015, 0.02)


def slat_of(y):
    for k in range(5):
        if y < SLATS[k + 1]:
            return k
    return 4


def plate():
    w, h = 256, 512
    img = Image(w, h, (0.1, 0.12, 0.15, 1.0))
    brush = Noise(2001, 8, 512)
    cloud = Noise(2002, 8, 16)
    wear = Noise(2003, 32, 64)

    def fn(x, y):
        k = slat_of(y)
        t, b = SLATS[k], SLATS[k + 1]
        dt, db = y - t, b - y
        de = min(dt, db, x, w - x)
        hh = 0.5 - 0.22 * smoothstep(5.0, 0.0, de) + 0.08 * smoothstep(3.0, 6.0, min(dt, db, x, w - x))
        cav = 0.0
        if k > 0:
            cav = max(cav, 0.7 * smoothstep(1.6, 0.2, dt))
        if k < 4:
            cav = max(cav, 0.7 * smoothstep(1.6, 0.2, db))
        return 1.0, hh, cav

    def tone(x, y):
        k = slat_of(min(h - 1, max(0, y)))
        return (SLAT_TONES[k] - 0.05 + 0.018 * brush.fbm(x / 32, y, 2) + 0.03 * cloud.fbm(x / 32, y / 32, 2)
                - 0.04 * (y - SLATS[k]) / (SLATS[k + 1] - SLATS[k]))

    relief(img, (0, 0, w, h), fn, GUNMETAL, depth=4, gain=1.0, spec=0.18, gloss=12, cavity=0.8, tone=tone)
    # Each slat's lower lip casts a little shadow on the next.
    for k in range(1, 5):
        for y in range(SLATS[k], SLATS[k] + 5):
            for x in range(w):
                img.darken(y * w + x, 0.35 * (1 - (y - SLATS[k]) / 5))

    def paint(covfn, col, alpha, box):
        x0, y0, x1, y1 = box
        for y in range(int(y0), int(y1)):
            for x in range(int(x0), int(x1)):
                c = covfn(x + 0.5, y + 0.5)
                if c > 0:
                    a = alpha * c * (0.55 + 0.45 * clamp(0.6 + wear.fbm(x / 6, y / 6, 3)))
                    img.over(y * w + x, col, a)

    # Slat 0: a hazard-striped stencil block.
    def hazard(x, y):
        inside = cover(sd_box(x, y, 66, 52, 38, 11, 1.5))
        ph = (x + y) % 16.0
        return inside * cover(min(abs(ph - 4.0), abs(ph - 20.0), abs(ph + 12.0)) * 0.707 * 1.4 - 4.0 * 0.707 * 1.4)

    paint(hazard, (0.70, 0.56, 0.14), 0.75, (24, 38, 110, 66))
    paint(lambda x, y: cover(abs(sd_box(x, y, 66, 52, 41, 14, 3)) - 0.9), (0.70, 0.56, 0.14), 0.6, (20, 34, 112, 70))
    # Slat 2: a teal arrow stencil pointing right, with a dash of stencil marks behind it.
    arrow = [(40, 250), (96, 250), (96, 240), (122, 256), (96, 272), (96, 262), (40, 262)]
    paint(lambda x, y: cover(sd_poly(x, y, arrow)), (0.12, 0.62, 0.58), 0.7, (36, 236, 126, 276))
    for k in range(3):
        paint(lambda x, y, k=k: cover(sd_box(x, y, 145 + 10 * k, 256, 3, 6, 0.5)), (0.12, 0.62, 0.58), 0.55,
              (138, 246, 176, 266))
    # Slat 3: a pink cog stencil.
    paint(lambda x, y: cover(max(sd_gear(x, y, 186, 358, 14, 19, 8, 0.25, 0.5)[0], 7.5 - math.hypot(x - 186, y - 358))),
          (0.88, 0.25, 0.58), 0.7, (164, 336, 208, 380))
    # Slat 1: a small gauge on a mounting plate.
    relief(img, (176, 133, 236, 175), lambda x, y: (cover(sd_box(x, y, 206, 153, 22, 15, 3)),
                                                     0.3 + 0.2 * clamp(-sd_box(x, y, 206, 153, 22, 15, 3) / 2), 0.0),
           BLUED, depth=3, gain=1.2, spec=0.3)
    gauge(img, 206, 153, 12.0, angle=-30)
    # Slat 4: a brass name plate held by two screws, engraved lines.
    shadow(img, (28, 446, 116, 476), lambda x, y: cover(sd_box(x, y, 72, 461, 40, 10, 2)), (1.2, 1.8), 1.2, 0.6, clip=True)

    def nameplate(x, y):
        d = sd_box(x, y, 72, 461, 40, 10, 2)
        line = min(abs(y - 458), abs(y - 464)) - 0.5
        ln = cover(line) * (abs(x - 76) < 26)
        return cover(d), 0.3 + 0.25 * clamp(-d / 2) - 0.05 * ln, 0.5 * ln

    relief(img, (28, 446, 116, 476), nameplate, BRASS, depth=3, gain=1.2, spec=0.55, gloss=20)
    for sx in (38, 106):
        rivet(img, sx, 461, 2.0, STEEL, spec=0.6)
    # The rivets along every slat's top and bottom.
    for k in range(5):
        for ry in (SLATS[k] + 7, SLATS[k + 1] - 7):
            for i in range(8):
                rivet(img, 14 + i * 32.57, ry, 2.6, GUNMETAL, spec=0.55)
    return img.save("plate.png")


# The piston, 256 x 32, lying across: a polished chrome rod from x 0 to ROD_X1, then a brass cylinder from CYL_X0 to
# CYL_X1 (at the right end) with a gland collar where the rod enters, bands and a riveted end cap. Transparent above,
# below and right of it.
ROD_CY, ROD_HALF, ROD_X1, CYL_X0, CYL_X1, CYL_HALF = 16, 4.5, 184, 180, 250, 11.0


def rod():
    w, h = 256, 32
    img = Image(w, h)
    cy = ROD_CY

    def cyl(y, half):
        v = clamp((y - cy) / half, -1, 1)
        return math.sqrt(max(0.0, 1 - v * v))

    def cyl_d(x, y):
        return sd_box(x, y, (CYL_X0 + CYL_X1) / 2, cy, (CYL_X1 - CYL_X0) / 2, CYL_HALF, 2.0)

    shadow(img, (0, 0, w - 2, h), lambda x, y: max(clamp(ROD_HALF + 0.5 - abs(y - cy)) * clamp(ROD_X1 - x),
                                                  cover(cyl_d(x, y))), (1.0, 2.2), 1.2, 0.45)

    def rod_fn(x, y):
        if x > ROD_X1 + 1:
            return 0.0, 0.0, 0.0
        return clamp(ROD_HALF + 0.5 - abs(y - cy)) * clamp(ROD_X1 + 0.5 - x), 0.55 * cyl(y, ROD_HALF + 0.5), 0.0

    relief(img, (0, cy - 8, ROD_X1 + 2, cy + 8), rod_fn, CHROME, depth=6, gain=1.3, spec=0.9, gloss=36)
    # A bright reflection streak along the rod's top.
    for x in range(0, ROD_X1):
        for y in range(cy - 4, cy - 1):
            img.over(y * w + x, (1, 1, 1), 0.35 * math.exp(-((y + 0.5 - (cy - 2.4)) / 0.6) ** 2))

    def body_fn(x, y):
        d = cyl_d(x, y)
        t = x - CYL_X0
        hh = 0.55 * cyl(y, CYL_HALF + 0.5) - 0.1 * smoothstep(2.0, 0.0, -d)
        cav = 0.0
        for bx in (CYL_X0 + 17, CYL_X0 + 38):
            b = abs(x - bx)
            hh += 0.08 * cover(b - 2.5)
            cav = max(cav, 0.4 * math.exp(-((b - 3.0) / 0.5) ** 2))
        return cover(d), hh, cav

    relief(img, (CYL_X0 - 2, 0, w, h), body_fn, BRASS, depth=7, gain=1.2, spec=0.6, gloss=22)

    def gland(x, y):
        d = sd_box(x, y, CYL_X0 + 3, cy, 4, CYL_HALF + 1.5, 1.2)
        return cover(d), 0.55 * cyl(y, CYL_HALF + 2) + 0.1, 0.0

    def cap(x, y):
        d = sd_box(x, y, CYL_X1 - 5, cy, 5, CYL_HALF + 1.0, 1.5)
        return cover(d), 0.55 * cyl(y, CYL_HALF + 1.5) + 0.1, 0.0

    shadow(img, (CYL_X0 - 4, 0, w, h), lambda x, y: max(gland(x, y)[0], cap(x, y)[0]), (1.0, 1.0), 0.8, 0.5, clip=True)
    relief(img, (CYL_X0 - 4, 0, CYL_X0 + 10, h), gland, STEEL, depth=6, gain=1.25, spec=0.7, gloss=26)
    relief(img, (CYL_X1 - 12, 0, w, h), cap, STEEL, depth=6, gain=1.25, spec=0.7, gloss=26)
    for ry in (cy - 7, cy + 7):
        rivet(img, CYL_X1 - 5, ry, 1.5, BRASS, spec=0.7)
    # A small pink pressure light on the cylinder.
    gem(img, CYL_X0 + 27.5, cy - 0.5, 2.6, glow=0.0)
    return img.save("rod.png")


# --- The close: folded up, shorted out ------------------------------------------------------------------------------

# An electric arc, 128 x 32, white (tinted, added): a jagged zigzag from the left edge to the right at the middle row,
# a small fork, a bright core and a soft glow. Clear above and below.
def arc():
    w, h = 128, 32
    img = Image(w, h, (1.0, 1.0, 1.0, 0.0))
    rng = random.Random(2101)
    pts = [(0.0, 16.0), (128.0, 16.0)]
    amp = 6.5
    for _ in range(5):
        new = [pts[0]]
        for a, b in zip(pts, pts[1:]):
            mx, my = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2 + rng.uniform(-amp, amp)
            new += [(mx + rng.uniform(-amp * 0.3, amp * 0.3), max(9.0, min(23.0, my))), b]
        pts = new
        amp *= 0.55
    segs = list(zip(pts, pts[1:]))
    # A fork off a point a third along.
    fk = pts[len(pts) // 3]
    fork = [fk]
    x, y = fk
    for i in range(5):
        x += 5 + rng.uniform(0, 3)
        y += rng.uniform(0.5, 3.0) * (1 if fk[1] < 16 else -1) * (-1 if i % 2 else 1) + (2 if fk[1] < 16 else -2)
        fork.append((x, max(8.0, min(24.0, y))))
    fsegs = list(zip(fork, fork[1:]))
    for py in range(h):
        for px in range(w):
            X, Y = px + 0.5, py + 0.5
            d = min(sd_segment(X, Y, a[0], a[1], b[0], b[1]) for a, b in segs)
            df = min(sd_segment(X, Y, a[0], a[1], b[0], b[1]) for a, b in fsegs)
            t = (X - fk[0]) / (fork[-1][0] - fk[0])
            a = cover(d - 0.55, 0.8) + 0.45 * math.exp(-(d / 2.6) ** 2) + 0.15 * math.exp(-(d / 6.0) ** 2)
            a = max(a, (cover(df - 0.35, 0.8) * 0.85 + 0.3 * math.exp(-(df / 2.2) ** 2)) * clamp(1.2 - t))
            a *= 1 - smoothstep(12.0, 15.5, abs(Y - 16))
            img.over(py * w + px, (1, 1, 1), clamp(a))
    return img.save("arc.png")


# A spark's streak, 128 x 16, white (tinted, added): brightest near its right end (the head), fading to the left, soft
# across. Nothing reaches its edges.
def spark():
    w, h = 128, 16
    img = Image(w, h, (1.0, 1.0, 1.0, 0.0))
    cy = h / 2
    for y in range(h):
        for x in range(w):
            t = (x + 0.5) / w
            v = y + 0.5 - cy
            sigma = 0.8 + 1.4 * t
            streak = math.exp(-(v / sigma) ** 2) * t ** 2.2
            headglow = 0.6 * math.exp(-((x + 0.5 - 114) / 6) ** 2 - (v / 2.6) ** 2)
            a = (streak + headglow) * (1 - smoothstep(0.93, 0.995, t))
            img.over(y * w + x, (1, 1, 1), clamp(a))
    return img.save("spark.png")


# A puff of smoke, 128 x 128, white (tinted): round cartoon lobes melted together, soft edged, a little thinner in the
# creases between lobes. Nothing reaches its edges.
SMOKE_LOBES = ((64, 70, 30), (40, 76, 22), (88, 76, 22), (52, 48, 22), (78, 46, 20), (64, 92, 20), (30, 58, 15),
               (98, 56, 15), (64, 32, 16))


def smoke():
    s = 128
    img = Image(s, s, (1.0, 1.0, 1.0, 0.0))
    n = Noise(2201, 16, 16)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            ds = sorted(math.hypot(X - lx, Y - ly) - lr for lx, ly, lr in SMOKE_LOBES)
            d = smin(ds[0], ds[1], 6.0)
            d += 1.5 * n.fbm(X / 8, Y / 8, 2)
            a = cover(d + 2.0, 5.0)
            # The creases: where two lobes meet inside, a little thinner.
            crease = math.exp(-((ds[1] - ds[0]) / 2.5) ** 2) * clamp(-ds[1] / 4)
            # Fuller where the lobes are deepest.
            a *= 0.72 + 0.28 * clamp(-d / 16) - 0.06 * crease
            img.over(y * s + x, (1, 1, 1), clamp(a))
    return img.save("smoke.png")


def check():
    ok = True
    ok &= check_seam("body.png", across=False)
    ok &= check_seam("body.png", across=True)
    ok &= check_seam("pipe.png", across=False)
    ok &= check_seam("rail.png", across=True)
    ok &= check_seam("trim.png", across=True)
    for name in ("gear.png", "gear_steel.png", "crest.png", "glow.png", "mote.png", "spark.png", "smoke.png"):
        ok &= check_edges(name)
    ok &= check_edges("rod.png", ("left",))
    ok &= check_edges("arc.png", ("left", "right"))
    ok &= check_edges("pipe.png", ("top", "bottom"))
    ok &= check_edges("rail.png", ("left", "right", "top"))
    return ok


MAKERS = [body, pipe, rail, trim, gear, gear_steel, crest, glow, tabs, buttons, mote, plate, rod, arc, spark, smoke]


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
