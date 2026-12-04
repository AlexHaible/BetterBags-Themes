#!/usr/bin/env python3
# Makes the Races - Dwarf theme's art (a BetterBags Next theme): Ironforge, the Great Forge and the Great Anvil at the
# heart of a city carved into a mountain. Massive dark granite for the body, laid in large ashlar blocks with faint
# joints; a bronze band down the inner side, its dark iron inlaid with a chain of stepped dwarven diamonds and a recessed
# rune slot (its runes a file of their own, glowing with forge light); a granite lintel with a riveted bronze trim along
# the top, a bronze trim along the bottom; bronze-framed iron corner caps with hexagonal bosses for a small bag; a hexagonal
# bronze shield with an anvil and crossed hammers for the crest; dark iron tabs and bronze, iron and ruby buttons. For the
# open (the bag hammered out of glowing metal): a sheet of hammered metal, the warhammer, a spark, a shockwave ring,
# embers. For the close (quenched in steam and shut like a vault door): steam, the vault door's two leaves, its locking
# bar, its wheel and the ring of runes that lights round it.
# Everything is lit from the top left; metal and carving are drawn as height fields and shaded, so they read as relief,
# not flat shapes. Art in its own colours is drawn untinted (Color White); light (runes, embers, the glow, the plate,
# the spark, the ring, steam, the lock's runes) is white, its shape in the alpha, so the theme tints it. Standard library
# only. Run from the addon's root:
#   python3 tools/next_dwarf.py             (everything, then the checks)
#   python3 tools/next_dwarf.py body band   (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Dwarf")

# The light: from the top left and in front (y down, as the files are).
LIGHT = (-0.55, -0.62, 0.56)
_ln = math.sqrt(sum(c * c for c in LIGHT))
LIGHT = tuple(c / _ln for c in LIGHT)
HALF = (LIGHT[0], LIGHT[1], LIGHT[2] + 1.0)
_hn = math.sqrt(sum(c * c for c in HALF))
HALF = tuple(c / _hn for c in HALF)

# Materials: ramps from shadow to highlight (t 0..1), flat ground at about 0.55.
BRONZE = [(0.0, (0.18, 0.10, 0.04)), (0.25, (0.36, 0.21, 0.08)), (0.45, (0.56, 0.35, 0.14)), (0.58, (0.70, 0.45, 0.20)),
          (0.75, (0.85, 0.62, 0.33)), (0.9, (0.96, 0.78, 0.50)), (1.0, (1.0, 0.85, 0.60))]
IRON = [(0.0, (0.05, 0.05, 0.06)), (0.3, (0.13, 0.13, 0.15)), (0.55, (0.24, 0.25, 0.28)), (0.78, (0.42, 0.44, 0.48)),
        (1.0, (0.78, 0.80, 0.84))]
STEEL = [(0.0, (0.09, 0.09, 0.10)), (0.3, (0.24, 0.24, 0.26)), (0.55, (0.44, 0.45, 0.47)), (0.8, (0.68, 0.69, 0.71)),
         (1.0, (0.93, 0.94, 0.95))]
# The body's granite: very dark and warm, low in contrast, so ivory text reads on it (its flat ground, 0.55, is the
# body's average, about (0.20, 0.18, 0.17)).
GRANITE = [(0.0, (0.06, 0.05, 0.05)), (0.3, (0.12, 0.11, 0.10)), (0.55, (0.20, 0.18, 0.17)), (0.8, (0.30, 0.27, 0.25)),
           (1.0, (0.42, 0.38, 0.35))]
# The lintel's granite: the same stone, a little lighter (dressed and catching the forge's light).
LINTEL_GRANITE = [(t, tuple(v * 1.45 for v in c)) for t, c in GRANITE]
RUBY = [(0.0, (0.12, 0.01, 0.02)), (0.35, (0.34, 0.03, 0.06)), (0.55, (0.56, 0.07, 0.10)), (0.8, (0.80, 0.18, 0.20)),
        (1.0, (1.0, 0.58, 0.52))]
TIMBER = [(0.0, (0.13, 0.07, 0.03)), (0.3, (0.27, 0.16, 0.08)), (0.55, (0.42, 0.26, 0.13)), (0.8, (0.56, 0.37, 0.20)),
          (1.0, (0.72, 0.53, 0.32))]
LEATHER = [(0.0, (0.07, 0.04, 0.02)), (0.3, (0.16, 0.09, 0.05)), (0.55, (0.27, 0.16, 0.08)), (0.8, (0.40, 0.26, 0.14)),
           (1.0, (0.60, 0.44, 0.28))]
# The hammered plate, white to be tinted: its shading stays between about 0.75 and 1.0.
PALE = [(0.0, (0.66, 0.66, 0.66)), (0.4, (0.80, 0.80, 0.80)), (0.55, (0.88, 0.88, 0.88)), (0.8, (0.96, 0.96, 0.96)),
        (1.0, (1.0, 1.0, 1.0))]
EMBER = (1.0, 0.5, 0.12)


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



# --- Dwarven shapes -------------------------------------------------------------------------------------------------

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


def sd_steps(u, v, rx, ry, n):
    """A stepped diamond (the dwarven lozenge, its edges in n square steps from its top to its side), from its middle:
    the union of n boxes, each a step wider and a step shorter."""
    sx, sy = rx / n, ry / n
    return min(sd_box(u, v, 0, 0, (k + 1) * sx, ry - k * sy) for k in range(n))


# Runes, each strokes in a box -1..1 tall and -0.75..0.75 wide (y down), angular as dwarven runes are cut.
RUNES = [
    [((0, -1), (0, 1)), ((0, -1), (-0.72, -0.32)), ((0, -1), (0.72, -0.32))],
    [((-0.72, -1), (-0.72, 1)), ((0.72, -1), (0.72, 1)), ((-0.72, -1), (0.72, 1)), ((0.72, -1), (-0.72, 1))],
    [((0, -1), (0, 1)), ((0, 0.25), (-0.72, -0.55)), ((0, 0.25), (0.72, -0.55))],
    [((-0.5, -1), (-0.5, 1)), ((-0.5, -1), (0.62, -0.5)), ((0.62, -0.5), (-0.5, 0.0)), ((-0.5, 0.0), (0.62, 0.5)),
     ((0.62, 0.5), (-0.5, 1))],
    [((0, -1), (0.72, 0)), ((0.72, 0), (0, 1)), ((0, 1), (-0.72, 0)), ((-0.72, 0), (0, -1)), ((0, -0.4), (0, 0.4))],
    [((-0.45, -1), (-0.45, 1)), ((-0.45, -1), (0.62, -0.5)), ((-0.45, -0.3), (0.62, 0.2))],
    [((-0.6, -1), (-0.6, 1)), ((-0.6, -0.6), (0.62, 0.0)), ((0.62, 0.0), (-0.6, 0.6))],
    [((-0.7, -1), (0.7, 1)), ((0.7, -1), (-0.7, 1)), ((-0.7, -1), (0.7, -1)), ((-0.7, 1), (0.7, 1))],
]


def rune_d(k, u, v):
    """Distance (in the rune's units) from a rune's strokes."""
    return min(sd_segment(u, v, a[0], a[1], b[0], b[1]) for a, b in RUNES[k % len(RUNES)])


def dome(x, y, cx, cy, r, base=0.45, rise=0.45):
    """A rivet's head: coverage and height."""
    d = math.hypot(x - cx, y - cy)
    return cover(d - r), base + rise * math.sqrt(max(0.0, 1 - (d / r) ** 2)), 0.0


def rivet(img, cx, cy, r, material=IRON, strength=0.5, spec=0.55):
    """A rivet with its shadow, cast only on what is drawn under it."""
    shadow(img, (cx - r - 1, cy - r - 1, cx + r + 1, cy + r + 1), lambda x, y: cover(math.hypot(x - cx, y - cy) - r),
           (0.8 + r * 0.15, 1.0 + r * 0.2), 0.6 + r * 0.15, strength, clip=True)
    relief(img, (cx - r - 2, cy - r - 2, cx + r + 2, cy + r + 2), lambda x, y: dome(x, y, cx, cy, r), material,
           depth=r * 0.9, gain=1.2, spec=spec, gloss=22)


def hex_boss(img, cx, cy, a, material=BRONZE, ruby=0.0, top=0.45):
    """A hexagonal boss: a faceted frustum, apothem a, its flat top top of it; a ruby cabochon in it if ruby."""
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
               lambda x, y: dome(x, y, cx, cy, ruby, 0.3, 0.6), RUBY, depth=ruby * 0.8, gain=1.3, spec=0.8, gloss=30)


def periodic_dist(v, period):
    """Distance from v to the nearest multiple of period."""
    return abs(((v + period / 2) % period) - period / 2)


# --- Resting art ----------------------------------------------------------------------------------------------------

# The body, 256 x 256, opaque, tiled at its own size: dark warm granite laid in four courses of 64, blocks 80 to 144
# long, each a shade of its own, the joints very faint (a body's brick texture was once too strong to read text on), each
# block's top and left arris lit a little and its bottom and right shaded a little, feldspar flecks and a fine grain.
COURSE = 64


def body():
    s = 256
    rng = random.Random(1849)
    grain = Noise(11, 64, 64)
    cloud = Noise(12, 8, 8)
    speck = Noise(13, 128, 128)
    fleck = Noise(14, 256, 256)
    courses = []
    start = rng.randrange(0, s)
    for c in range(s // COURSE):
        widths = []
        while sum(widths) < s:
            left = s - sum(widths)
            if left <= 144:
                if left < 80:
                    widths[-1] += left
                else:
                    widths.append(left)
                break
            widths.append(rng.choice((80, 96, 112, 128)))
        start = (start + rng.randint(40, 72)) % s
        edges = []
        x = start
        for w in widths:
            edges.append((x, w, rng.uniform(-0.03, 0.03)))
            x += w
        courses.append(edges)
    img = Image(s, s)
    for y in range(s):
        c = y // COURSE
        yy = y - c * COURSE + 0.5
        for x in range(s):
            for bx, bw, tone in courses[c]:
                xx = (x - bx) % s + 0.5
                if xx < bw:
                    break
            dl, dr, dt, db = xx, bw - xx, yy, COURSE - yy
            edge = min(dl, dr, dt, db)
            v = 0.55 + tone
            v += 0.03 * smoothstep(3.0, 0.5, min(dt, dl))
            v -= 0.035 * smoothstep(3.0, 0.5, min(db, dr))
            v -= 0.075 * smoothstep(1.3, 0.3, edge)
            v += 0.025 * grain.fbm(x / 4, y / 4, 3) + 0.035 * cloud.fbm(x / 32, y / 32, 2)
            # Granite's grains: pale feldspar, dark mica, a scatter of single bright flecks.
            v += 0.05 * smoothstep(0.72, 0.92, speck.at(x * 0.5, y * 0.5))
            v -= 0.05 * smoothstep(0.7, 0.9, speck.at(x * 0.5 + 61, y * 0.5 + 37))
            v += 0.04 * smoothstep(0.86, 0.98, fleck.at(x, y))
            img.over(y * s + x, ramp(GRANITE, v), 1.0)
    n = s * s
    print("  body mean RGB (%.3f, %.3f, %.3f)" % (sum(img.r) / n, sum(img.g) / n, sum(img.b) / n))
    return img.save("body.png")


# The inner band, 32 x 256, repeating down the bag: bronze fillets at both long edges, between them dark iron with a
# fine bronze line inside each fillet and a chain of stepped bronze diamonds down its middle, a bronze rivet between each
# pair; at its middle a bronze frame round a recessed, empty rune slot (rows SLOT_Y0 to SLOT_Y1, SLOT_HW either side of
# the middle), where runes.png's runes glow. Repeats down; its sides are the band's own edges.
BAND_W, BAND_H = 32, 256
SLOT_CY, SLOT_Y0, SLOT_Y1, SLOT_HW = 128, 118, 138, 5.5
SLOT_RUNES = ((123.0, 0), (133.0, 1))
SLOT_RUNE_SIZE = 3.8


def band():
    w, h = BAND_W, BAND_H
    img = Image(w, h)
    grain = Noise(21, 8, 64)
    cx = w / 2

    relief(img, (0, 0, w, h), lambda x, y: (clamp(x - 2.5) * clamp(w - 2.5 - x), 0.3, 0.0), IRON, depth=2, gain=1.0,
           spec=0.12, gloss=10, tone=lambda x, y: 0.05 * grain.fbm(x / 4, y / 4, 3) - 0.04)

    def lines(x, y):
        d = min(abs(x - 6.5), abs(x - 25.5)) - 0.55
        return cover(d), 0.45, 0.0

    relief(img, (0, 0, w, h), lines, BRONZE, depth=2, spec=0.4)
    cells = [16 + 32 * k for k in range(8) if k not in (3, 4)]

    def chain(x, y):
        cy = 16 + 32 * math.floor((y - 16) / 32 + 0.5)
        if cy not in cells or abs(y - cy) > 13 or abs(x - cx) > 10:
            return 0.0, 0.0, 0.0
        d1 = abs(sd_steps(x - cx, y - cy, 8, 11, 4)) - 0.85
        d2 = sd_steps(x - cx, y - cy, 3, 4.5, 2)
        if d1 < d2:
            return cover(d1), 0.3 + 0.25 * clamp(-d1 / 0.85), 0.0
        return cover(d2), 0.3 + 0.2 * clamp(-d2 / 2.0), 0.0

    shadow(img, (0, 0, w, h), lambda x, y: chain(x, y)[0], (0.7, 1.0), 0.7, 0.6, clip=True)
    relief(img, (0, 0, w, h), chain, BRONZE, depth=2.5, gain=1.2, spec=0.5, gloss=18)
    for k in range(9):
        if k != 4:
            rivet(img, cx, 32 * k, 2.4, BRONZE, spec=0.6)

    # The rune slot's bronze frame, chamfered, and the recess inside it.
    def frame(x, y):
        dout = sd_chamfer(x, y, cx, SLOT_CY, 8.6, 15.5, 4.5)
        din = sd_chamfer(x, y, cx, SLOT_CY, SLOT_HW + 1.2, 11.2, 3)
        return cover(max(dout, -din)), 0.2 + 0.35 * min(clamp(-dout / 2.6), clamp(din / 1.8)), 0.0

    shadow(img, (cx - 11, SLOT_CY - 18, cx + 11, SLOT_CY + 18),
           lambda x, y: cover(sd_chamfer(x, y, cx, SLOT_CY, 8.6, 15.5, 4.5)), (1.0, 1.5), 1.2, 0.6, clip=True)
    relief(img, (cx - 11, SLOT_CY - 18, cx + 11, SLOT_CY + 18), frame, BRONZE, depth=3, gain=1.25, spec=0.55, gloss=18)

    def slot(x, y):
        d = sd_chamfer(x, y, cx, SLOT_CY, SLOT_HW + 1.2, 11.2, 3)
        ds = sd_chamfer(x, y, cx, SLOT_CY, SLOT_HW, 10, 2.5)
        # Its walls slope in; its floor is deep in shadow, deepest under its top and left lips.
        lip = clamp(1 - (x - (cx - SLOT_HW)) / 4) * 0.3 + clamp(1 - (y - SLOT_Y0) / 4) * 0.35
        return cover(d), 0.15 + 0.2 * clamp((ds + 1.2) / 1.2), 0.62 + lip

    relief(img, (cx - 9, SLOT_CY - 13, cx + 9, SLOT_CY + 13), slot, IRON, depth=2, spec=0.05, cavity=0.85)

    def fillets(x, y):
        for ex in (2.0, w - 2.0):
            a = abs(x - ex)
            if a < 2.6:
                return clamp(2.5 - a), 0.25 + 0.4 * math.sqrt(max(0.0, 1 - (a / 2.3) ** 2)), 0.0
        return 0.0, 0.0, 0.0

    relief(img, (0, 0, w, h), fillets, BRONZE, depth=3, gain=1.2, spec=0.6, gloss=18)
    for y in range(h):
        for x in range(w):
            g = 0.5 * max(math.exp(-((x + 0.5 - 4.4) / 0.6) ** 2), math.exp(-((x + 0.5 - (w - 4.4)) / 0.6) ** 2))
            if g > 0.01:
                img.darken(y * w + x, g)
    return img.save("band.png")


# The runes in the band's slot, 32 x 256, white (tinted, added): two angular runes stacked in the slot, a soft halo round
# them; nothing anywhere else.
def runes():
    w, h = BAND_W, BAND_H
    img = Image(w, h, (1.0, 1.0, 1.0, 0.0))
    s = SLOT_RUNE_SIZE
    for y in range(SLOT_Y0 - 10, SLOT_Y1 + 10):
        for x in range(w):
            a = 0.0
            for gy, k in SLOT_RUNES:
                d = rune_d(k, (x + 0.5 - w / 2) / s, (y + 0.5 - gy) / s) * s
                a = max(a, cover(d - 0.7, 0.9) + 0.45 * math.exp(-(d / 2.4) ** 2))
            img.over(y * w + x, (1, 1, 1), clamp(a))
    return img.save("runes.png")


# The lintel along the top, 128 x 32, repeating along: a granite lintel (a little lighter than the body) from row
# LINTEL_TOP, its top edge chamfered (lit), a joint every 64, a small stepped diamond carved over each rivet; a bronze trim
# under it riveted every 32; a soft shadow under that. Clear above the lintel.
LINTEL_TOP, LINTEL_FACE, LINTEL_BOTTOM, LINTEL_TRIM = 3, 8, 20, 29


def lintel():
    w, h = 128, 32
    img = Image(w, h)
    grain = Noise(31, 32, 8)
    speck = Noise(32, 64, 16)

    def stone(x, y):
        if y < LINTEL_TOP - 0.5 or y > LINTEL_BOTTOM + 1:
            return 0.0, 0.0, 0.0
        c = clamp(y - LINTEL_TOP + 0.5) * clamp(LINTEL_BOTTOM + 0.5 - y)
        if y < LINTEL_FACE:
            hh = 0.1 + 0.4 * (y - LINTEL_TOP) / (LINTEL_FACE - LINTEL_TOP)
        else:
            hh = 0.5
        joint = periodic_dist(x, 64)
        hh -= 0.1 * smoothstep(1.3, 0.3, joint)
        cav = 0.45 * smoothstep(1.2, 0.2, joint)
        dx = ((x - 16) % 32) - 16
        dd = abs(sd_steps(dx, y - 14, 6, 3.6, 3)) - 0.5
        hh -= 0.08 * cover(dd)
        cav = max(cav, 0.55 * cover(dd))
        return c, hh, cav

    def tone(x, y):
        return (0.03 * grain.fbm(x / 4, y / 4, 3) + 0.04 * smoothstep(0.72, 0.92, speck.at(x * 0.5, y * 0.5))
                - 0.04 * smoothstep(0.7, 0.9, speck.at(x * 0.5 + 21, y * 0.5 + 5)))

    relief(img, (0, 0, w, LINTEL_BOTTOM + 2), stone, LINTEL_GRANITE, depth=4, gain=1.1, spec=0.06, tone=tone)

    def trim(x, y):
        if y < LINTEL_BOTTOM - 0.5 or y > LINTEL_TRIM + 0.5:
            return 0.0, 0.0, 0.0
        c = clamp(y - LINTEL_BOTTOM + 0.5) * clamp(LINTEL_TRIM + 0.5 - y)
        if y < LINTEL_BOTTOM + 2.2:
            hh = 0.3 + 0.2 * math.sin(clamp((y - LINTEL_BOTTOM) / 2.2) * math.pi)
        else:
            t = (y - LINTEL_BOTTOM - 2.2) / (LINTEL_TRIM - LINTEL_BOTTOM - 2.2)
            hh = 0.35 + 0.18 * math.sin(clamp(t) * math.pi) - 0.1 * smoothstep(0.8, 1.0, t)
        cav = 0.5 * math.exp(-((y - (LINTEL_BOTTOM + 2.3)) / 0.5) ** 2)
        return c, hh, cav

    relief(img, (0, LINTEL_BOTTOM - 1, w, LINTEL_TRIM + 2), trim, BRONZE, depth=3.5, gain=1.15, spec=0.5, gloss=18)
    for k in range(-1, 5):
        rivet(img, 16 + 32 * k, 25.6, 2.3, BRONZE, spec=0.6)
    # The shadow the lintel casts on the wall under it.
    for y in range(LINTEL_TRIM + 1, h):
        for x in range(w):
            img.over(y * w + x, (0.03, 0.02, 0.01), 0.5 * (1 - (y - LINTEL_TRIM) / (h - LINTEL_TRIM + 0.5)))
    return img.save("lintel.png")


# The bottom trim, 128 x 16, repeating along: a bronze trim, a bead at each edge, its band riveted every 32 with a small
# stepped diamond engraved between the rivets.
def trim():
    w, h = 128, 16
    img = Image(w, h)
    grain = Noise(41, 32, 4)

    def fn(x, y):
        if y < 2.5:
            hh = 0.25 + 0.25 * math.sin(clamp(y / 2.5) * math.pi)
        elif y > 13.5:
            hh = 0.25 + 0.25 * math.sin(clamp((h - y) / 2.5) * math.pi)
        else:
            t = (y - 2.5) / 11
            hh = 0.33 + 0.12 * math.sin(t * math.pi)
        cav = 0.55 * max(math.exp(-((y - 2.6) / 0.5) ** 2), math.exp(-((y - 13.4) / 0.5) ** 2))
        dd = abs(sd_steps(((x + 16) % 32) - 16, y - 8, 5, 3.2, 2)) - 0.5
        hh -= 0.08 * cover(dd)
        cav = max(cav, 0.5 * cover(dd))
        return 1.0, hh, cav

    relief(img, (0, 0, w, h), fn, BRONZE, depth=3.5, gain=1.15, spec=0.5, gloss=18,
           tone=lambda x, y: 0.03 * grain.fbm(x / 4, y / 4, 2))
    for k in range(-1, 5):
        rivet(img, 16 + 32 * k, 8, 2.6, BRONZE, spec=0.6)
    return img.save("trim.png")


# The crest by the title, 128 x 128: a hexagonal bronze shield, point up, its rim chamfered and riveted at its corners, a
# field of dark iron with a fine bronze line inside the rim; on it a bronze anvil, two crossed steel hammers behind it;
# soft shadows. Nothing reaches its edges.
CREST_C = (62, 61)


def crest():
    s = 128
    img = Image(s, s)
    cx, cy = CREST_C
    R = 55
    outer = hex_points(cx, cy, R)
    inner = hex_points(cx, cy, R - 9)
    line_pts = hex_points(cx, cy, R - 14)
    grain = Noise(51, 32, 32)
    shadow(img, (0, 0, s, s), lambda x, y: cover(sd_poly(x, y, outer)), (2.0, 3.0), 2.4, 0.5)

    def field(x, y):
        d = sd_poly(x, y, inner)
        return cover(d + 0.5), 0.2 + 0.15 * clamp(-d / 30), 0.0

    relief(img, (cx - R, cy - R, cx + R, cy + R), field, IRON, depth=3, gain=1.0, spec=0.2, gloss=10,
           tone=lambda x, y: 0.06 * clamp(1 - math.hypot(x - cx + 14, y - cy + 16) / 50) + 0.03 * grain.fbm(x / 4, y / 4, 2) - 0.03)
    relief(img, (cx - R, cy - R, cx + R, cy + R), lambda x, y: (cover(abs(sd_poly(x, y, line_pts)) - 0.6), 0.45, 0.0),
           BRONZE, depth=2, spec=0.5)

    def rim(x, y):
        do = sd_poly(x, y, outer)
        di = sd_poly(x, y, inner)
        return cover(max(do, -di)), 0.2 + 0.4 * min(clamp(-do / 4), clamp(di / 3.5)), 0.0

    relief(img, (cx - R - 2, cy - R - 2, cx + R + 2, cy + R + 2), rim, BRONZE, depth=4, gain=1.25, spec=0.55, gloss=20)
    for px, py in hex_points(cx, cy, R - 6.5):
        rivet(img, px, py, 2.4, BRONZE, spec=0.7)

    # Two hammers crossed behind the anvil: steel heads, their hafts bound in bronze.
    def hammer_parts(x, y, ax, ay, bx, by):
        L = math.hypot(bx - ax, by - ay)
        ux, uy = (bx - ax) / L, (by - ay) / L
        px, py = x - bx, y - by
        along, across = px * ux + py * uy, -px * uy + py * ux
        dhead = sd_chamfer(across, along, 0, 0, 12.5, 5.5, 3)
        dhaft = sd_segment(x, y, ax, ay, bx, by) - 2.4
        dknob = sd_circle(x, y, ax, ay, 3.4)
        return dhead, dhaft, dknob, across, along

    hammers = [(40, 94, 84, 40), (84, 94, 40, 40)]

    def hammer_shape(x, y):
        best = 0.0
        for hm in hammers:
            dh, df, dk, _, _ = hammer_parts(x, y, *hm)
            best = max(best, cover(min(dh, df, dk)))
        return best

    shadow(img, (cx - 46, cy - 46, cx + 46, cy + 46), hammer_shape, (1.8, 2.6), 1.6, 0.6, clip=True)
    for hm in hammers:
        def haft(x, y, hm=hm):
            dh, df, dk, _, _ = hammer_parts(x, y, *hm)
            d = min(df, dk)
            if dh < 0.5:
                return 0.0, 0.0, 0.0
            ax, ay, bx, by = hm
            t = clamp(((x - ax) * (bx - ax) + (y - ay) * (by - ay)) / ((bx - ax) ** 2 + (by - ay) ** 2))
            band_ = 0.08 * math.cos(t * 2 * math.pi * 9)
            return cover(d), 0.25 + 0.3 * clamp(-d / 2.4) + band_, 0.0

        def head(x, y, hm=hm):
            dh, df, dk, across, along = hammer_parts(x, y, *hm)
            face = 0.12 * smoothstep(9.5, 11.5, abs(across))
            return cover(dh), 0.25 + 0.4 * clamp(-dh / 2.5) - face, 0.0

        relief(img, (cx - 46, cy - 46, cx + 46, cy + 46), haft, BRONZE, depth=3, gain=1.2, spec=0.5, gloss=16)
        relief(img, (cx - 46, cy - 46, cx + 46, cy + 46), head, STEEL, depth=3.5, gain=1.25, spec=0.6, gloss=24)

    # The anvil, from the side: its horn to the left, its face across the top, a waist, a flared foot.
    ox, oy = cx - 62, cy - 61 + 4
    anvil = [(x + ox, y + oy) for x, y in [(24, 60), (36, 56), (40, 54), (95, 54), (95, 64), (84, 67), (75, 71), (75, 80),
                                         (87, 85), (90, 92), (35, 92), (38, 85), (50, 80), (50, 71), (42, 68), (34, 64)]]

    shadow(img, (cx - 46, cy - 20, cx + 46, cy + 46), lambda x, y: cover(sd_poly(x, y, anvil)), (2.0, 3.0), 2.0, 0.65,
           clip=True)

    def anvil_fn(x, y):
        d = sd_poly(x, y, anvil)
        hh = 0.25 + 0.4 * clamp(-d / 3.5)
        # The face's edge: a line where the face's steel plate meets the body.
        seam = math.exp(-((y - (oy + 64.5)) / 0.6) ** 2) * (x > ox + 44)
        return cover(d), hh - 0.08 * seam, 0.4 * seam

    relief(img, (cx - 46, cy - 20, cx + 46, cy + 46), anvil_fn, BRONZE, depth=4, gain=1.3, spec=0.65, gloss=22,
           tone=lambda x, y: 0.05 * (y < oy + 64.5) - 0.04 * clamp((y - oy - 64) / 28))
    return img.save("crest.png")


# A soft round glow, 128 x 128, white (its shape in the alpha; tinted, added): the forge's light breathing round the
# crest. It fades to nothing well before its edges.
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


# A small bag's corner cap, 64 x 64: a square block of dark iron framed in bronze, its corners chamfered, a rivet in each
# corner of its frame and a hexagonal boss with a ruby in its middle; it sits over the corner where the band down the
# side meets the lintel along the top (or the trim along the bottom), covering the join. (The first version was a thin
# L of bronze at the very corner: seen in game, the band and lintel never met under it, a hollow of bare granite inside
# it.) One picture for every corner, lit from the top left; nothing reaches its edges.
def corners():
    s = 64
    img = Image(s, s)
    cx = cy = 30.5
    hw, ch, rim = 27.0, 9.0, 6.0

    def outer(x, y):
        return sd_chamfer(x, y, cx, cy, hw, hw, ch)

    def inner(x, y):
        return sd_chamfer(x, y, cx, cy, hw - rim, hw - rim, ch - rim * 0.6)

    shadow(img, (0, 0, s, s), lambda x, y: cover(outer(x, y)), (1.6, 2.2), 1.6, 0.55)
    grain = Noise(77, 16, 16)

    def field(x, y):
        d = inner(x, y)
        # A stepped dwarven diamond engraved in the iron, round the boss.
        g = abs(sd_steps(x - cx, y - cy, 15, 15, 4)) - 0.6
        return cover(d + 0.5), 0.25 - 0.1 * cover(g), 0.45 * cover(g)

    relief(img, (0, 0, s, s), field, IRON, depth=3, gain=1.0, spec=0.25, gloss=12,
           tone=lambda x, y: 0.03 * grain.fbm(x / 3, y / 3, 2))

    def frame(x, y):
        do, di = outer(x, y), inner(x, y)
        return cover(max(do, -di)), 0.2 + 0.4 * min(clamp(-do / 3.5), clamp(di / 3)), 0.0

    relief(img, (0, 0, s, s), frame, BRONZE, depth=3.5, gain=1.25, spec=0.55, gloss=20)
    k = hw - rim / 2
    for dx, dy in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        rivet(img, cx + dx * (k - 4.5), cy + dy * (k - 4.5), 2.2, BRONZE, spec=0.7)
    hex_boss(img, cx, cy, 9.0, BRONZE, ruby=3.2, top=0.45)
    return img.save("corner.png")


def plaque(w, h, name, field, edge_w, chamfer, glow_=0.0, inner_line=False, tone_shift=0.0, edge_shift=0.0, rivet_x=6.0,
           rivet_mat=BRONZE):
    """A plaque: chamfered corners, a raised angular bronze edge round a field (iron, bronze or ruby), lit from the top
    left, a rivet in each end cap; glow_ lights its field from inside with the forge's ember (a chosen tab)."""
    img = Image(w, h)
    cx, cy = w / 2, h / 2
    hw, hh = w / 2 - 0.3, h / 2 - 0.3
    grain = Noise(71, 32, 8)

    def edge(x, y):
        d = sd_chamfer(x, y, cx, cy, hw, hh, chamfer)
        if d > 0.5 or d < -edge_w - 0.5:
            return 0.0, 0.0, 0.0
        t = -d
        k = edge_w * 0.42
        hgt = 0.2 + 0.3 * min(clamp(t / k), clamp((edge_w - t) / k))
        return cover(d) * clamp(edge_w + 0.5 + d), hgt, 0.0

    def inner(x, y):
        d = sd_chamfer(x, y, cx, cy, hw - edge_w + 0.5, hh - edge_w + 0.5, max(1.0, chamfer - edge_w * 0.4))
        return cover(d), 0.3 - 0.1 * smoothstep(0, 6, -d), 0.0

    def tone(x, y):
        return tone_shift - 0.1 * (y - cy) / hh + 0.025 * grain.fbm(x / 6, y / 4, 2)

    relief(img, (0, 0, w, h), inner, field, depth=2, gain=1.0, spec=0.35 if field is RUBY else 0.15, gloss=10,
           tone=tone)
    if glow_:
        for y in range(h):
            for x in range(w):
                i = y * w + x
                u = (x + 0.5 - cx) / (hw * 0.85)
                v = (y + 0.5 - cy) / (hh * 0.9)
                g = glow_ * math.exp(-(u * u * 1.2 + v * v * 1.6)) * clamp(-sd_chamfer(x + 0.5, y + 0.5, cx, cy, hw - edge_w, hh - edge_w, chamfer) / 3)
                if g > 0.003:
                    img.over(i, EMBER, g)
    if inner_line:
        def line(x, y):
            d = sd_chamfer(x, y, cx, cy, hw - edge_w - 2.5, hh - edge_w - 2.5, max(1.0, chamfer - edge_w - 1))
            return cover(abs(d) - 0.55), 0.4, 0.0
        relief(img, (0, 0, w, h), line, BRONZE, depth=1.5, spec=0.5, tone=lambda x, y: edge_shift)
    relief(img, (0, 0, w, h), edge, BRONZE, depth=3, gain=1.2, spec=0.55, gloss=18, tone=lambda x, y: edge_shift)
    if rivet_x:
        for rx in (rivet_x, w - rivet_x):
            rivet(img, rx, cy, 2.1, rivet_mat, spec=0.6)
    return img.save(name)


def tabs():
    plaque(128, 32, "tab.png", IRON, 3.2, 6, tone_shift=-0.06, rivet_x=7.5)
    plaque(128, 32, "tab_selected.png", IRON, 3.6, 6, glow_=0.55, inner_line=True, tone_shift=0.06, edge_shift=0.09,
           rivet_x=7.5)


def buttons():
    plaque(128, 32, "button.png", BRONZE, 3, 5, tone_shift=-0.12, rivet_x=6.5, rivet_mat=IRON)
    plaque(128, 32, "button_iron.png", IRON, 3, 5, tone_shift=0.0, rivet_x=6.5)
    plaque(128, 32, "button_ruby.png", RUBY, 3, 5, tone_shift=-0.07, rivet_x=6.5)


# An ember, 32 x 32, white (tinted, added): a bright core, a soft falloff. Nothing reaches its edges.
def ember():
    s = 32
    img = Image(s, s, (1.0, 1.0, 1.0, 0.0))
    c = s / 2
    for y in range(s):
        for x in range(s):
            r = math.hypot(x + 0.5 - c, y + 0.5 - c) / c
            a = (math.exp(-(r / 0.13) ** 2) + 0.5 * math.exp(-(r / 0.36) ** 2)) * (1 - smoothstep(0.8, 0.98, r))
            img.over(y * s + x, (1, 1, 1), clamp(a))
    return img.save("ember.png")


# --- The open: hammered out of glowing metal ------------------------------------------------------------------------

# A sheet of hammered metal seen flat, 256 x 256, white to grey (the theme tints it white-hot, orange, then a dull red):
# facets of hammer blows over all of it, lit from the top left, its edges soft and ragged as metal still molten, clear
# well before the file's edges.
def plate():
    s = 256
    img = Image(s, s, (1.0, 1.0, 1.0, 0.0))
    rng = random.Random(121)
    edge_noise = Noise(122, 16, 16)
    cell = 22.0
    n = int(s / cell) + 2
    dents = []
    for j in range(-1, n):
        for i in range(-1, n):
            dents.append(((i + rng.uniform(0.15, 0.85)) * cell, (j + rng.uniform(0.15, 0.85)) * cell,
                          rng.uniform(0.8, 1.2)))
    grid = {}
    for dx, dy, k in dents:
        grid.setdefault((int(dx // cell), int(dy // cell)), []).append((dx, dy, k))

    def fn(x, y):
        u, v = (x - s / 2) / (s / 2), (y - s / 2) / (s / 2)
        q = (abs(u) ** 5 + abs(v) ** 5) ** 0.2
        q += 0.07 * edge_noise.fbm(x / 16, y / 16, 3)
        c = 1 - smoothstep(0.74, 0.93, q)
        if c <= 0:
            return 0.0, 0.0, 0.0
        gi, gj = int(x // cell), int(y // cell)
        best = 1e9
        for j in range(gj - 1, gj + 2):
            for i in range(gi - 1, gi + 2):
                for dx, dy, k in grid.get((i, j), ()):
                    dd = ((x - dx) ** 2 + (y - dy) ** 2) * k
                    if dd < best:
                        best = dd
        hh = 0.5 * best / (cell * cell)
        return c, hh, 0.0

    relief(img, (0, 0, s, s), fn, PALE, depth=6, gain=0.9, spec=0.0)
    return img.save("plate.png")


# The warhammer, 512 x 128, lying across, in its own colours: a bronze pommel at the left, a leather-wrapped grip, a
# bronze collar, an ash haft, a bronze socket, then the dark iron head spanning the file's height (HEAD_X0 to HEAD_X1):
# its steel striking faces at the top and the bottom (the bottom is the face that strikes), two bronze bands round its
# waist, a rune inlaid in bronze on its side. Transparent elsewhere.
HAMMER_CY, HANDLE_HALF, GRIP_HALF = 64, 10.5, 11.5
GRIP_X0, GRIP_X1, HAFT_X1, HEAD_X0, HEAD_X1 = 15, 152, 404, 420, 508


def hammer():
    w, h = 512, 128
    img = Image(w, h)
    cy = HAMMER_CY
    grain = Noise(131, 128, 16)
    rust = Noise(132, 16, 32)

    def cyl(y, half):
        v = clamp((y - cy) / half, -1, 1)
        return math.sqrt(max(0.0, 1 - v * v))

    shadow(img, (2, cy - 16, HEAD_X0, cy + 16),
           lambda x, y: clamp(min(x - 2, HEAD_X0 + 4 - x)) * clamp(GRIP_HALF + 0.5 - abs(y - cy)), (1.2, 3.0), 2.0, 0.4)

    def haft(x, y):
        if x < GRIP_X1 - 2 or x > HAFT_X1 + 2:
            return 0.0, 0.0, 0.0
        return clamp(HANDLE_HALF + 0.5 - abs(y - cy)), 0.5 * cyl(y, HANDLE_HALF + 0.5), 0.0

    relief(img, (GRIP_X1 - 3, cy - 14, HAFT_X1 + 3, cy + 14), haft, TIMBER, depth=4, gain=1.1, spec=0.15, gloss=10,
           tone=lambda x, y: 0.12 * grain.fbm(x / 24, y / 1.2, 3) + 0.05 * math.sin(y * 1.7 + 3 * grain.at(x / 40, y / 3)))

    def grip(x, y):
        if x < GRIP_X0 or x > GRIP_X1 + 1:
            return 0.0, 0.0, 0.0
        c = clamp(GRIP_HALF + 0.5 - abs(y - cy)) * clamp(x - GRIP_X0 + 0.5) * clamp(GRIP_X1 + 0.5 - x)
        ph = ((x + (y - cy) * 0.6) / 7.5) % 1.0
        hh = 0.45 * cyl(y, GRIP_HALF + 0.5) + 0.12 * math.sin(ph * math.pi)
        return c, hh, 0.65 * smoothstep(0.14, 0.0, min(ph, 1 - ph))

    relief(img, (GRIP_X0 - 1, cy - 14, GRIP_X1 + 2, cy + 14), grip, LEATHER, depth=4, gain=1.1, spec=0.12, gloss=8,
           tone=lambda x, y: 0.04 * grain.fbm(x / 3, y / 3, 2))

    def collar(x0, x1, half, ridges):
        def fn(x, y):
            d = sd_chamfer(x, y, (x0 + x1) / 2, cy, (x1 - x0) / 2, half, 2.5)
            t = (x - x0) / (x1 - x0)
            hh = 0.3 + 0.3 * cyl(y, half + 0.5) + 0.1 * abs(math.sin(t * math.pi * ridges))
            return cover(d), hh, 0.0
        shadow(img, (x0 - 2, cy - half - 2, x1 + 2, cy + half + 2), lambda x, y: fn(x, y)[0], (1.0, 1.5), 1.0, 0.5,
               clip=True)
        relief(img, (x0 - 2, cy - half - 2, x1 + 2, cy + half + 2), fn, BRONZE, depth=4, gain=1.2, spec=0.6, gloss=20)

    collar(GRIP_X1 - 1, GRIP_X1 + 11, 13.5, 2)
    collar(GRIP_X0 - 4, GRIP_X0 + 4, 13, 1)

    # The pommel: a faceted bronze cap at the grip's end.
    def pommel(x, y):
        d = sd_chamfer(x, y, 9, cy, 7, 15, 5.5)
        return cover(d), 0.25 + 0.45 * clamp(-d / 4), 0.0

    relief(img, (0, cy - 18, 20, cy + 18), pommel, BRONZE, depth=4, gain=1.25, spec=0.6, gloss=20)
    rivet(img, 9.5, cy, 2.6, RUBY, spec=0.8)

    # The head.
    head_pts = [(HEAD_X0, 0), (HEAD_X1, 0), (HEAD_X1, 13), (HEAD_X1 - 10, 23), (HEAD_X1 - 10, 105), (HEAD_X1, 115),
                (HEAD_X1, 128), (HEAD_X0, 128), (HEAD_X0, 115), (HEAD_X0 + 10, 105), (HEAD_X0 + 10, 23), (HEAD_X0, 13)]
    hx = (HEAD_X0 + HEAD_X1) / 2

    def head(x, y):
        d = sd_poly(x, y, head_pts)
        hh = 0.3 + 0.32 * clamp(-d / 5)
        cap = math.exp(-((y - 14.5) / 0.7) ** 2) + math.exp(-((y - 113.5) / 0.7) ** 2)
        frame = abs(sd_chamfer(x, y, hx, cy, 26, 18, 6)) - 0.6
        hh -= 0.06 * cover(frame)
        return cover(d), hh - 0.08 * cap, max(0.5 * cap, 0.55 * cover(frame))

    relief(img, (HEAD_X0 - 2, 0, HEAD_X1 + 2, h), head, IRON, depth=4, gain=1.2, spec=0.4, gloss=16,
           tone=lambda x, y: 0.05 * rust.fbm(x / 6, y / 6, 3) - 0.06)

    def caps(x, y):
        if 14.5 < y < 113.5:
            return 0.0, 0.0, 0.0
        d = sd_poly(x, y, head_pts)
        c = cover(d) * (clamp(14.5 - y) if y < 64 else clamp(y - 113.5))
        return c, 0.3 + 0.32 * clamp(-d / 5), 0.0

    relief(img, (HEAD_X0 - 2, 0, HEAD_X1 + 2, h), caps, STEEL, depth=4, gain=1.25, spec=0.7, gloss=28)
    for by in (31, 97):
        def bandfn(x, y, by=by):
            d = sd_chamfer(x, y, hx, by, (HEAD_X1 - HEAD_X0) / 2 - 8, 4.5, 1.5)
            return cover(d), 0.3 + 0.35 * clamp(-d / 2.2), 0.0
        shadow(img, (HEAD_X0, by - 8, HEAD_X1, by + 8), lambda x, y, bandfn=bandfn: bandfn(x, y)[0], (1.0, 1.6), 1.2,
               0.6, clip=True)
        relief(img, (HEAD_X0, by - 8, HEAD_X1, by + 8), bandfn, BRONZE, depth=3.5, gain=1.25, spec=0.6, gloss=20)
        for rx in (HEAD_X0 + 15, HEAD_X1 - 15):
            rivet(img, rx, by, 2.0, IRON, spec=0.6)
    # The rune, inlaid in bronze, in its engraved frame.
    rs = 13.0

    def rune(x, y):
        d = rune_d(0, (x - hx) / rs, (y - cy) / rs) * rs - 1.6
        return cover(d), 0.3 + 0.25 * clamp(-d / 1.6), 0.0

    shadow(img, (hx - 14, cy - 16, hx + 14, cy + 16), lambda x, y: rune(x, y)[0], (0.8, 1.2), 0.8, 0.7, clip=True)
    relief(img, (hx - 14, cy - 16, hx + 14, cy + 16), rune, BRONZE, depth=3, gain=1.25, spec=0.65, gloss=20)
    # The socket where the haft enters the head.
    collar(HAFT_X1 - 2, HEAD_X0 + 3, 14, 3)
    return img.save("hammer.png")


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


# A shockwave, 256 x 256, white (tinted, added): a thin bright ring at radius 100, a soft glow either side, faint light
# inside. Nothing reaches its edges.
def ring():
    s = 256
    img = Image(s, s, (1.0, 1.0, 1.0, 0.0))
    c = s / 2
    for y in range(s):
        for x in range(s):
            r = math.hypot(x + 0.5 - c, y + 0.5 - c)
            a = math.exp(-((r - 100) / 2.2) ** 2) + 0.4 * math.exp(-((r - 100) / 9.0) ** 2)
            a += 0.06 * (1 - smoothstep(0, 100, r))
            a *= 1 - smoothstep(118, 127, r)
            img.over(y * s + x, (1, 1, 1), clamp(a))
    return img.save("ring.png")


# --- The close: quenched and shut -----------------------------------------------------------------------------------

# A puff of steam, 128 x 128, white (tinted): a round falloff broken by billows of noise, denser low in it. Nothing
# reaches its edges.
def steam():
    s = 128
    img = Image(s, s, (1.0, 1.0, 1.0, 0.0))
    n = Noise(141, 8, 8)
    m = Noise(142, 16, 16)
    c = s / 2
    for y in range(s):
        for x in range(s):
            u, v = (x + 0.5 - c) / c, (y + 0.5 - c) / c
            r = math.hypot(u, v)
            billow = 0.5 + 0.5 * n.fbm(x / 16, y / 16, 3)
            fine = 0.5 + 0.5 * m.fbm(x / 6, y / 6, 2)
            a = (1 - smoothstep(0.2, 0.9, r + 0.32 * (billow - 0.5))) * (0.45 + 0.4 * billow + 0.15 * fine)
            a *= 1 - smoothstep(0.88, 0.99, r)
            img.over(y * s + x, (1, 1, 1), clamp(a))
    return img.save("steam.png")


# The vault door's leaves, 256 x 512 each, opaque, in their own colours, repeating down (tiled every 512 units down a
# tall bag): dark iron plate in a bronze frame on its outer side, a thick bronze rim on its leading edge (where the leaves
# meet: door_left's right, door_right's left), key-pattern bands across (bronze edges, a dark channel with a chain of
# stepped bronze diamonds) every 256 (at 0, so across the seam, and 256), each panel between them with a raised lip,
# rows of heavy rivets, an embossed stepped diamond and a bronze hex boss with a ruby. Each leaf is drawn on its own and
# lit from the top left (not mirrored).
DOOR_W, DOOR_H = 256, 512
DOOR_FRAME = 14
DOOR_RIM = 226
DOOR_BANDS = (0, 256, 512)
DOOR_BAND_HALF = 18


def door(left, name):
    w, h = DOOR_W, DOOR_H
    img = Image(w, h, (0.08, 0.08, 0.09, 1.0))
    grain = Noise(151 if left else 161, 16, 64)
    pits = Noise(152 if left else 162, 64, 128)

    def lx(x):
        return x if left else w - x

    def gx(u):
        return u if left else w - u

    def band_t(y):
        return min((y - b for b in DOOR_BANDS), key=abs)

    def plate(x, y):
        u = lx(x)
        e = min(abs(band_t(y)) - DOOR_BAND_HALF, u - DOOR_FRAME, DOOR_RIM - u)
        ridge = clamp(1 - abs(e - 13) / 4)
        hh = 0.4 + 0.22 * ridge - 0.1 * smoothstep(17, 19, e)
        return 1.0, hh, 0.0

    def plate_tone(x, y):
        return (0.05 * grain.fbm(x / 16, y / 8, 3) - 0.03 * smoothstep(0.6, 0.85, pits.at(x / 4, y / 4))
                - 0.05 * lx(x) / w * (1 if left else -1) - 0.09)

    relief(img, (0, 0, w, h), plate, IRON, depth=3, gain=1.1, spec=0.18, gloss=12, tone=plate_tone)

    # The embossed stepped diamonds in each panel.
    for py in (128, 384):
        pcx = gx((DOOR_FRAME + DOOR_RIM) / 2)

        def emboss(x, y, py=py, pcx=pcx):
            d1 = abs(sd_steps(x - pcx, y - py, 62, 74, 6)) - 1.8
            d2 = abs(sd_steps(x - pcx, y - py, 30, 36, 3)) - 1.5
            d = min(d1, d2)
            return cover(d), 0.42 + 0.22 * clamp(-d / 1.8), 0.0

        box = (pcx - 66, py - 78, pcx + 66, py + 78)
        shadow(img, box, lambda x, y, emboss=emboss: emboss(x, y)[0], (1.2, 1.8), 1.2, 0.55, clip=True)
        relief(img, box, emboss, IRON, depth=3, gain=1.2, spec=0.3, gloss=14, tone=plate_tone)
        hex_boss(img, pcx, py, 13, BRONZE, ruby=4.2, top=0.4)

    # The rivets: rows along each panel's top and bottom, columns down its sides.
    for b in DOOR_BANDS:
        for ry in (b - DOOR_BAND_HALF - 6, b + DOOR_BAND_HALF + 6):
            if -6 < ry < h + 6:
                for u in range(52, 200, 32):
                    rivet(img, gx(u), ry, 3.4, IRON, spec=0.5)
    for top in (DOOR_BAND_HALF + 6, 256 + DOOR_BAND_HALF + 6):
        for k in range(9):
            ry = top + k * 26
            for u in (DOOR_FRAME + 6, DOOR_RIM - 6):
                rivet(img, gx(u), ry, 3.4, IRON, spec=0.5)

    # The bands across: bronze edges, the channel between them, its chain of diamonds.
    def band_edges(x, y):
        u = lx(x)
        if u < DOOR_FRAME - 2 or u > DOOR_RIM + 2:
            return 0.0, 0.0, 0.0
        at = abs(band_t(y))
        if at > DOOR_BAND_HALF + 0.5 or at < 11.5:
            return 0.0, 0.0, 0.0
        s_ = (at - 12) / (DOOR_BAND_HALF - 12)
        return clamp(DOOR_BAND_HALF + 0.5 - at) * clamp(at - 11.5), 0.25 + 0.3 * math.sin(clamp(s_) * math.pi), 0.0

    def channel(x, y):
        u = lx(x)
        if u < DOOR_FRAME - 2 or u > DOOR_RIM + 2:
            return 0.0, 0.0, 0.0
        t = band_t(y)
        if abs(t) > 12:
            return 0.0, 0.0, 0.0
        return clamp(12.5 - abs(t)), 0.2, 0.25 + 0.4 * clamp(1 - (t + 12) / 4)

    def chain(x, y):
        u = lx(x)
        if u < DOOR_FRAME or u > DOOR_RIM:
            return 0.0, 0.0, 0.0
        t = band_t(y)
        if abs(t) > 11:
            return 0.0, 0.0, 0.0
        cu = DOOR_FRAME + 14 + 28 * math.floor((u - DOOR_FRAME) / 28)
        du = (u - cu)
        d1 = abs(sd_steps(du, t, 10, 8.5, 3)) - 0.95
        d2 = sd_steps(du, t, 3, 3, 1)
        d3 = sd_box(abs(du), t, 14, 0, 4.5, 0.95) if abs(du) > 9 else 9.0
        d = min(d1, d2, d3)
        return cover(d), 0.3 + 0.25 * clamp(-d / 1.0), 0.0

    band_box = (0, 0, w, h)
    shadow(img, band_box, lambda x, y: band_edges(x, y)[0], (1.0, 2.0), 1.6, 0.55, clip=True)
    relief(img, band_box, channel, IRON, depth=2, gain=1.0, spec=0.1, tone=lambda x, y: -0.12, cavity=0.8)
    relief(img, band_box, band_edges, BRONZE, depth=3.5, gain=1.2, spec=0.55, gloss=18)
    shadow(img, band_box, lambda x, y: chain(x, y)[0], (0.8, 1.2), 0.8, 0.6, clip=True)
    relief(img, band_box, chain, BRONZE, depth=2.5, gain=1.2, spec=0.55, gloss=18)

    # The bronze frame on the outer side and the thick rim on the leading edge.
    def frame(x, y):
        u = lx(x)
        if u > DOOR_FRAME + 0.5:
            return 0.0, 0.0, 0.0
        hh = 0.25 + 0.3 * min(clamp(u / 4), clamp((DOOR_FRAME - u) / 4))
        return clamp(DOOR_FRAME + 0.5 - u), hh, 0.0

    def rim(x, y):
        u = lx(x)
        if u < DOOR_RIM - 0.5:
            return 0.0, 0.0, 0.0
        k = u - DOOR_RIM
        if k < 4:
            hh = 0.2 + 0.35 * k / 4
        elif k < 18:
            hh = 0.55 + 0.05 * math.sin((k - 4) / 14 * math.pi)
        elif k < 25:
            hh = 0.5 + 0.18 * math.sin((k - 18) / 7 * math.pi)
        else:
            hh = 0.5 - 0.25 * (k - 25) / 5
        cav = 0.5 * math.exp(-((k - 18) / 0.6) ** 2) + 0.4 * smoothstep(28, 30, k)
        return clamp(u - DOOR_RIM + 0.5), hh, cav

    edge_box = (0, 0, w, h)
    shadow(img, edge_box, lambda x, y: max(frame(x, y)[0], rim(x, y)[0]), (1.4, 2.0), 2.0, 0.6, clip=True)
    relief(img, edge_box, frame, BRONZE, depth=3.5, gain=1.2, spec=0.5, gloss=18,
           tone=lambda x, y: 0.03 * grain.fbm(x / 8, y / 8, 2))
    relief(img, edge_box, rim, BRONZE, depth=3.5, gain=1.2, spec=0.55, gloss=18,
           tone=lambda x, y: 0.03 * grain.fbm(x / 8, y / 8, 2) + 0.03)
    for k in range(8):
        ry = 32 + 64 * k
        rivet(img, gx(DOOR_FRAME / 2), ry, 2.8, IRON, spec=0.6)
        rivet(img, gx(DOOR_RIM + 11), ry, 4.2, IRON, spec=0.6)
    return img.save(name)


def doors():
    door(True, "door_left.png")
    door(False, "door_right.png")


# The locking bar, 128 x 32, lying across: a polished steel bar, a bronze cap at each end with a rivet. Transparent
# round it.
def bolt():
    w, h = 128, 32
    img = Image(w, h)
    cy = 15

    def bar(x, y):
        if x < 16 or x > 112:
            return 0.0, 0.0, 0.0
        v = clamp((y - cy) / 5.5, -1, 1)
        groove = max(math.exp(-((x - 30) / 0.7) ** 2), math.exp(-((x - 98) / 0.7) ** 2))
        return clamp(5.5 + 0.5 - abs(y - cy)), 0.5 * math.sqrt(max(0.0, 1 - v * v)) - 0.1 * groove, 0.5 * groove

    def caps(x, y):
        d = min(sd_chamfer(x, y, 13, cy, 7.5, 10, 4), sd_chamfer(x, y, 115, cy, 7.5, 10, 4))
        return cover(d), 0.25 + 0.4 * clamp(-d / 3.5), 0.0

    shadow(img, (0, 0, w, h), lambda x, y: max(bar(x, y)[0], caps(x, y)[0]), (1.2, 1.8), 1.3, 0.45)
    relief(img, (0, 0, w, h), bar, STEEL, depth=4, gain=1.25, spec=0.8, gloss=30)
    relief(img, (0, 0, w, h), caps, BRONZE, depth=4, gain=1.25, spec=0.6, gloss=20)
    for rx in (13, 115):
        rivet(img, rx, cy, 2.4, IRON, spec=0.6)
    return img.save("bolt.png")


# The vault's locking wheel, 256 x 256: a bronze ring (WHEEL_IN to WHEEL_OUT from its middle) with twelve angular runes
# engraved round it at WHEEL_RUNE_R, beaded either side, six faceted spokes to a hub with a hexagonal boss. Transparent
# outside the ring and between the spokes. Symmetric about its vertical middle (the runes on the left are those on the
# right mirrored), as it is cut into halves, one on each leaf.
WHEEL_C, WHEEL_OUT, WHEEL_IN, WHEEL_RUNE_R, WHEEL_RUNE_SIZE = 128, 118, 94, 106, 5.6
WHEEL_HUB = 30


def wheel_rune_d(x, y):
    """Distance (pixels) from the strokes of the wheel's runes: twelve, at 15 + 30k degrees from the top, mirrored left
    to right, each upright along its radius (its top outward)."""
    dx, dy = x - WHEEL_C, y - WHEEL_C
    r = math.hypot(dx, dy)
    th = math.atan2(dx, -dy)
    a = abs(th)
    k = min(5, int(a / (math.pi / 6)))
    centre = (k + 0.5) * math.pi / 6
    u = (a - centre) * r / WHEEL_RUNE_SIZE
    v = -(r - WHEEL_RUNE_R) / WHEEL_RUNE_SIZE
    return rune_d(k + 2, u, v) * WHEEL_RUNE_SIZE


def wheel():
    s = 256
    img = Image(s, s)
    c = WHEEL_C

    def spoke_d(x, y):
        dx, dy = x - c, y - c
        best, across = 1e9, 0.0
        for k in range(6):
            ang = math.radians(60 * k)
            ux, uy = math.sin(ang), -math.cos(ang)
            along = dx * ux + dy * uy
            ac = -dx * uy + dy * ux
            if along < 0:
                continue
            half = 7.5 - 2.5 * clamp((along - WHEEL_HUB) / (WHEEL_IN - WHEEL_HUB))
            d = max(abs(ac) - half, along - (WHEEL_IN + 3))
            if d < best:
                best, across = d, ac / half
        return best, across

    def silhouette(x, y):
        r = math.hypot(x - c, y - c)
        return max(cover(max(r - WHEEL_OUT, WHEEL_IN - r)), cover(r - WHEEL_HUB), cover(spoke_d(x, y)[0]))

    shadow(img, (0, 0, s, s), silhouette, (1.5, 2.6), 2.0, 0.5)

    def spokes(x, y):
        d, ac = spoke_d(x, y)
        r = math.hypot(x - c, y - c)
        if r < WHEEL_HUB - 2 or r > WHEEL_IN + 4:
            return 0.0, 0.0, 0.0
        return cover(d), 0.25 + 0.35 * (1 - abs(clamp(ac, -1, 1))), 0.0

    relief(img, (0, 0, s, s), spokes, BRONZE, depth=4, gain=1.25, spec=0.55, gloss=18)

    def ring_fn(x, y):
        r = math.hypot(x - c, y - c)
        if r > WHEEL_OUT + 1 or r < WHEEL_IN - 1:
            return 0.0, 0.0, 0.0
        cv = cover(max(r - WHEEL_OUT, WHEEL_IN - r))
        k = r - WHEEL_IN
        span = WHEEL_OUT - WHEEL_IN
        hh = 0.25 + 0.3 * min(clamp(k / 3.5), clamp((span - k) / 3.5))
        bead = max(math.exp(-((r - (WHEEL_RUNE_R - 8)) / 0.9) ** 2), math.exp(-((r - (WHEEL_RUNE_R + 8)) / 0.9) ** 2))
        hh += 0.1 * bead
        d = wheel_rune_d(x, y) - 0.9
        hh -= 0.1 * cover(d)
        return cv, hh, 0.8 * cover(d)

    relief(img, (0, 0, s, s), ring_fn, BRONZE, depth=4, gain=1.25, spec=0.55, gloss=20)

    def hub(x, y):
        r = math.hypot(x - c, y - c)
        return cover(r - WHEEL_HUB), 0.25 + 0.3 * clamp((WHEEL_HUB - r) / 4), 0.0

    relief(img, (c - 34, c - 34, c + 34, c + 34), hub, BRONZE, depth=4, gain=1.25, spec=0.55, gloss=20)
    hex_boss(img, c, c, 17, BRONZE, ruby=0.0, top=0.5)
    hex_boss(img, c, c, 6.5, IRON, ruby=0.0, top=0.4)
    for k in range(6):
        ang = math.radians(60 * k + 30)
        rivet(img, c + 23 * math.sin(ang), c - 23 * math.cos(ang), 2.2, IRON, spec=0.6)
    return img.save("wheel.png")


# The lock's runes, 256 x 256, white (tinted, added): the wheel's runes alight, exactly where they are engraved, a soft
# halo round each and a faint glow along their ring. Nothing reaches its edges.
def lockrunes():
    s = 256
    img = Image(s, s, (1.0, 1.0, 1.0, 0.0))
    c = WHEEL_C
    for y in range(s):
        for x in range(s):
            r = math.hypot(x + 0.5 - c, y + 0.5 - c)
            if abs(r - WHEEL_RUNE_R) > 18:
                continue
            d = wheel_rune_d(x + 0.5, y + 0.5)
            a = cover(d - 0.9, 0.9) + 0.5 * math.exp(-(d / 3.0) ** 2) + 0.1 * math.exp(-((r - WHEEL_RUNE_R) / 7) ** 2)
            img.over(y * s + x, (1, 1, 1), clamp(a))
    return img.save("lockrunes.png")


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


def check():
    ok = True
    ok &= check_seam("body.png", across=False)
    ok &= check_seam("body.png", across=True)
    ok &= check_seam("band.png", across=False)
    ok &= check_seam("runes.png", across=False)
    ok &= check_seam("lintel.png", across=True)
    ok &= check_seam("trim.png", across=True)
    ok &= check_seam("door_left.png", across=False)
    ok &= check_seam("door_right.png", across=False)
    for name in ("crest.png", "glow.png", "ember.png", "plate.png", "spark.png", "ring.png", "steam.png", "bolt.png",
                 "wheel.png", "lockrunes.png"):
        ok &= check_edges(name)
    ok &= check_edges("corner.png")
    ok &= check_edges("hammer.png", ("top", "bottom"))
    ok &= check_edges("lintel.png", ("left", "right", "bottom"))
    ok &= check_edges("runes.png", ("top", "bottom"))
    return ok


MAKERS = [body, band, runes, lintel, trim, crest, glow, corners, tabs, buttons, ember, plate, hammer, spark, ring, steam,
          doors, bolt, wheel, lockrunes]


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
