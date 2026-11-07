#!/usr/bin/env python3
# Makes the Races - Night Elf theme's art (a BetterBags Next theme): Darnassus and the Kaldorei. Classical kaldorei
# stonework (circular pavilions, slender arches, white marble with vines, moonstones and star runes), moonwells of
# silvery water, Elune's crescent, owls, perpetual twilight. A deep twilight body with faint stars; a moonsilver
# colonnade along the top; a moonsilver rail twined with a jade vine along the bottom; Elune's crescent cradling a
# moonstone between two leaf blades for the crest; violet enamel tabs and violet, twilight and rose buttons edged in
# moonsilver. For the open (the bag blooms like a moonlit flower, wisps drifting out): a moonflower petal, a wisp. For
# the close (it dissolves into fireflies and owl feathers under a crescent moon): a firefly, an owl feather, the moon.
# Everything is lit from the top left; metal and stone are drawn as height fields and shaded, so they read as relief.
# Art in its own colours is drawn untinted (Color White); light (the glow, the mote, the wisp, the firefly, the moon) is
# white, its shape in the alpha, so the theme tints it. Modelled on next_dwarf.py. Standard library only. Run from the
# addon's root:
#   python3 tools/next_nightelf.py             (everything, then the checks)
#   python3 tools/next_nightelf.py body arch   (only those)
# The folder also holds older art made by other means (PROTECTED below); this script never writes those names.
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "NightElf")
PROTECTED = {"roots.png", "under.png", "bough.png", "frond.png", "corner_top.png", "corner_bottom.png"}

# The light: from the top left and in front (y down, as the files are).
LIGHT = (-0.55, -0.62, 0.56)
_ln = math.sqrt(sum(c * c for c in LIGHT))
LIGHT = tuple(c / _ln for c in LIGHT)
HALF = (LIGHT[0], LIGHT[1], LIGHT[2] + 1.0)
_hn = math.sqrt(sum(c * c for c in HALF))
HALF = tuple(c / _hn for c in HALF)

# Materials: ramps from shadow to highlight (t 0..1), flat ground at about 0.55.
SILVER = [(0.0, (0.09, 0.08, 0.15)), (0.28, (0.30, 0.30, 0.42)), (0.55, (0.60, 0.61, 0.72)), (0.78, (0.82, 0.84, 0.92)),
          (1.0, (0.98, 0.98, 1.0))]
VIOLET = [(0.0, (0.05, 0.02, 0.10)), (0.3, (0.14, 0.07, 0.27)), (0.55, (0.25, 0.14, 0.44)), (0.8, (0.40, 0.28, 0.62)),
          (1.0, (0.64, 0.54, 0.84))]
TWILIGHT = [(0.0, (0.03, 0.03, 0.06)), (0.3, (0.07, 0.06, 0.12)), (0.55, (0.12, 0.10, 0.20)), (0.8, (0.20, 0.18, 0.31)),
            (1.0, (0.33, 0.30, 0.47))]
ROSE = [(0.0, (0.11, 0.02, 0.06)), (0.3, (0.28, 0.06, 0.15)), (0.55, (0.46, 0.11, 0.25)), (0.8, (0.66, 0.26, 0.40)),
        (1.0, (0.90, 0.60, 0.70))]
JADE = [(0.0, (0.03, 0.09, 0.09)), (0.3, (0.09, 0.24, 0.22)), (0.55, (0.20, 0.44, 0.40)), (0.8, (0.38, 0.65, 0.59)),
        (1.0, (0.72, 0.90, 0.85))]
LAVENDER_STONE = [(0.0, (0.14, 0.09, 0.27)), (0.35, (0.38, 0.30, 0.62)), (0.6, (0.63, 0.55, 0.88)),
                  (0.85, (0.86, 0.81, 0.99)), (1.0, (1.0, 1.0, 1.0))]
MOONSTONE = [(0.0, (0.08, 0.16, 0.34)), (0.35, (0.32, 0.53, 0.80)), (0.6, (0.58, 0.79, 0.97)), (0.85, (0.84, 0.94, 1.0)),
             (1.0, (1.0, 1.0, 1.0))]
LAVENDER = (0.74, 0.64, 0.98)
PALE_BLUE = (0.62, 0.84, 1.0)

BODY_MEAN = (0.085, 0.07, 0.14)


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

    def add(self, i, col, k):
        """Adds light to what is drawn (a glow on it), keeping its alpha."""
        self.r[i] = min(1.0, self.r[i] + col[0] * k)
        self.g[i] = min(1.0, self.g[i] + col[1] * k)
        self.b[i] = min(1.0, self.b[i] + col[2] * k)

    def darken(self, i, amount):
        k = 1 - clamp(amount)
        self.r[i] *= k
        self.g[i] *= k
        self.b[i] *= k

    def save(self, name):
        if name in PROTECTED:
            sys.exit("refusing to overwrite " + name + ": it is not this script's")
        assert self.w & (self.w - 1) == 0 and self.h & (self.h - 1) == 0, name + " is not a power of two"
        write_png(os.path.join(OUT, name), self.w, self.h, (self.r, self.g, self.b, self.a))
        print("  wrote", name, self.w, "x", self.h)
        return self


def white(w, h, fn):
    """A white file, its shape in the alpha: fn(x, y) at each pixel's middle gives the alpha."""
    img = Image(w, h, (1.0, 1.0, 1.0, 0.0))
    for y in range(h):
        for x in range(w):
            img.a[y * w + x] = clamp(fn(x + 0.5, y + 0.5))
    return img


def relief(img, box, fn, material, depth=1.0, gain=1.25, spec=0.45, gloss=24, ambient=0.0, cavity=0.75, tone=None):
    """Draws a carved or cast shape: fn(x, y) at a pixel's middle gives (coverage, height, cavity); the height's slope,
    times depth, turns the surface toward or away from the light, the material's ramp gives its colour (tone(x, y) adds
    to its place on the ramp), a highlight where it faces the half vector, cavities darkened."""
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


def shadow(img, box, fn, offset=(2.0, 3.0), blur=3.0, strength=0.45, color=(0.02, 0.01, 0.05), clip=False):
    """A soft shadow of a shape (fn(x, y) its coverage) cast down and to the right, under what is drawn after; clipped,
    only on what is already drawn."""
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


# --- Kaldorei shapes ------------------------------------------------------------------------------------------------

def dome(x, y, cx, cy, r, base=0.45, rise=0.45):
    """A cabochon's or a stud's head: coverage and height."""
    d = math.hypot(x - cx, y - cy)
    return cover(d - r), base + rise * math.sqrt(max(0.0, 1 - (d / r) ** 2)), 0.0


def gem(img, cx, cy, r, material=LAVENDER_STONE, bezel=1.2, glint=True):
    """A cabochon moonstone in a fine silver bezel, with its shadow cast on what is under it and a glint of light."""
    R = r + bezel
    shadow(img, (cx - R - 1, cy - R - 1, cx + R + 1, cy + R + 1), lambda x, y: cover(math.hypot(x - cx, y - cy) - R),
           (0.6 + R * 0.12, 0.8 + R * 0.15), 0.5 + R * 0.12, 0.5, clip=True)

    def ring(x, y):
        d = math.hypot(x - cx, y - cy)
        return cover(d - R), 0.3 + 0.3 * clamp((R - d) / bezel), 0.0

    relief(img, (cx - R - 2, cy - R - 2, cx + R + 2, cy + R + 2), ring, SILVER, depth=R * 0.6, gain=1.2, spec=0.6,
           gloss=22)
    relief(img, (cx - r - 2, cy - r - 2, cx + r + 2, cy + r + 2), lambda x, y: dome(x, y, cx, cy, r, 0.3, 0.55),
           material, depth=r * 0.7, gain=1.1, spec=0.9, gloss=30, ambient=0.08)
    if glint:
        for y in range(max(0, int(cy - r)), min(img.h, int(cy + r + 1))):
            for x in range(max(0, int(cx - r)), min(img.w, int(cx + r + 1))):
                d = math.hypot(x + 0.5 - (cx - r * 0.35), y + 0.5 - (cy - r * 0.4))
                k = 0.5 * math.exp(-(d / max(0.6, r * 0.22)) ** 2)
                if k > 0.01 and img.a[y * img.w + x] > 0:
                    img.add(y * img.w + x, (1, 1, 1), k)


def bezier(p0, p1, p2, n=48):
    return [((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0],
             (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1], t)
            for t in (k / n for k in range(n + 1))]


def blade_at(x, y, pts, width, power=0.75):
    """A kaldorei leaf blade along a sampled curve: its signed distance and how far from its rib (0 rib, 1 edge)."""
    best, bt = 1e9, 0.0
    for i in range(len(pts) - 1):
        ax, ay, ta = pts[i]
        bx, by, tb = pts[i + 1]
        dx, dy = bx - ax, by - ay
        s = clamp(((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy))
        d = math.hypot(x - ax - dx * s, y - ay - dy * s)
        if d < best:
            best, bt = d, ta + (tb - ta) * s
    w = width * math.sin(math.pi * clamp(bt)) ** power
    return best - w, best / max(w, 0.01), bt


# --- Resting art ----------------------------------------------------------------------------------------------------

# The body, 256 x 256, opaque, tiled at its own size: deep twilight, a soft mottling like moonlight through leaves and a
# little indigo shade under them, a sparse scatter of tiny faint stars (some in small constellations, a few brighter).
# Scaled at the end so its mean is BODY_MEAN. Nothing busy, no joints: ivory text must read on it anywhere.
def body():
    s = 256
    leaves = Noise(11, 8, 8)
    fine = Noise(12, 32, 32)
    hue = Noise(13, 4, 4)
    rng = random.Random(1311)
    stars = []
    for _ in range(7):
        cx, cy = rng.uniform(0, s), rng.uniform(0, s)
        for _ in range(rng.randint(3, 5)):
            stars.append((cx + rng.uniform(-22, 22), cy + rng.uniform(-22, 22), rng.uniform(0.45, 0.7),
                          rng.uniform(0.10, 0.18)))
    for _ in range(46):
        stars.append((rng.uniform(0, s), rng.uniform(0, s), rng.uniform(0.4, 0.6), rng.uniform(0.04, 0.10)))
    for _ in range(5):
        stars.append((rng.uniform(0, s), rng.uniform(0, s), rng.uniform(0.6, 0.8), rng.uniform(0.28, 0.38)))
    img = Image(s, s)
    base = (0.085, 0.07, 0.14)
    light = (0.15, 0.15, 0.25)
    shade = (0.05, 0.04, 0.10)
    teal = (0.06, 0.09, 0.14)
    for y in range(s):
        for x in range(s):
            m = leaves.fbm(x / 32, y / 32, 3)
            lit = smoothstep(0.05, 0.55, m)
            dark = smoothstep(-0.1, -0.55, m)
            col = mix(base, light, 0.35 * lit)
            col = mix(col, shade, 0.4 * dark)
            col = mix(col, teal, 0.25 * smoothstep(0.0, 0.7, hue.fbm(x / 64, y / 64, 2)))
            v = 1 + 0.03 * fine.fbm(x / 8, y / 8, 2)
            col = (col[0] * v, col[1] * v, col[2] * v)
            i = y * s + x
            img.r[i], img.g[i], img.b[i], img.a[i] = col[0], col[1], col[2], 1.0
    for sx, sy, sig, amp in stars:
        for j in range(-4, 5):
            for k in range(-4, 5):
                x, y = (int(sx) + k) % s, (int(sy) + j) % s
                dx = ((x + 0.5 - sx + s / 2) % s) - s / 2
                dy = ((y + 0.5 - sy + s / 2) % s) - s / 2
                a = amp * math.exp(-(dx * dx + dy * dy) / (2 * sig * sig))
                if amp > 0.25:
                    a += amp * 0.12 * math.exp(-(dx * dx + dy * dy) / 8.0)
                if a > 0.002:
                    img.add(y * s + x, (0.80, 0.84, 1.0), a)
    n = s * s
    mean = (sum(img.r) / n, sum(img.g) / n, sum(img.b) / n)
    for i in range(n):
        img.r[i] *= BODY_MEAN[0] / mean[0]
        img.g[i] *= BODY_MEAN[1] / mean[1]
        img.b[i] *= BODY_MEAN[2] / mean[2]
    print("  body mean RGB (%.3f, %.3f, %.3f)" % (sum(img.r) / n, sum(img.g) / n, sum(img.b) / n))
    return img.save("body.png")


# The colonnade along the top, 128 x 32, repeating along: a slim moonsilver rail in rows 0 to ARCH_RAIL, under it two
# slender arches per tile (crowns at 32 and 96), each a fine double line with a lavender moonstone keystone; between them
# pendant posts (at 0 and 64) from the rail to a bead capital and a leaf-blade finial pointing down. Clear between the
# arches; nothing reaches its bottom row.
ARCH_RAIL = 5.0
ARCH_SPRING = 21.0


def arch():
    w, h = 128, 32

    def rail(x, y):
        if y > ARCH_RAIL + 0.5:
            return 0.0, 0.0, 0.0
        t = clamp(y / ARCH_RAIL)
        groove = math.exp(-((y - 3.6) / 0.45) ** 2)
        return clamp(ARCH_RAIL + 0.5 - y), 0.25 + 0.3 * math.sin(t * math.pi) - 0.08 * groove, 0.35 * groove

    def arches(x, y):
        u = x % 64
        if y > ARCH_SPRING + 1:
            return 0.0, 0.0, 0.0
        d1 = sd_ellipse(u, y, 32, ARCH_SPRING, 30.5, 14.5)
        d2 = sd_ellipse(u, y, 32, ARCH_SPRING, 25.5, 10.5)
        b1 = abs(d1 + 1.2) - 1.25
        b2 = abs(d2) - 0.6
        c = max(cover(b1), cover(b2))
        hh = max(0.3 + 0.3 * clamp(-b1 / 1.25), 0.25 + 0.15 * clamp(-b2 / 0.6) if b2 < 0.5 else 0.0)
        c *= clamp(ARCH_SPRING + 0.5 - y)
        return c, hh, 0.0

    def posts(x, y):
        dx = ((x + 32) % 64) - 32
        best_c, best_h = 0.0, 0.0
        if ARCH_RAIL - 1 < y < ARCH_SPRING:
            d = abs(dx) - 1.4
            best_c, best_h = cover(d), 0.3 + 0.3 * clamp(-d / 1.4)
        db = math.hypot(dx, y - (ARCH_SPRING + 0.8)) - 2.4
        if cover(db) > best_c:
            best_c, best_h = cover(db), 0.3 + 0.35 * math.sqrt(clamp(-db / 2.4))
        if ARCH_SPRING + 2 < y < 28:
            t = (y - (ARCH_SPRING + 2)) / (27.6 - (ARCH_SPRING + 2))
            hw = 2.7 * math.sin(math.pi * (0.25 + 0.75 * t)) ** 0.8 * (1 - t) ** 0.25
            d = abs(dx) - hw
            if cover(d) > best_c:
                best_c, best_h = cover(d), 0.3 + 0.3 * (1 - clamp(abs(dx) / max(hw, 0.3)))
        return best_c, best_h, 0.0

    def silhouette(x, y):
        return max(rail(x, y)[0], arches(x, y)[0], posts(x, y)[0])

    img = Image(w, h)
    shadow(img, (0, 0, w, h), silhouette, (0.8, 1.4), 1.1, 0.55)
    relief(img, (0, 0, w, h), arches, SILVER, depth=2.5, gain=1.2, spec=0.55, gloss=20)
    relief(img, (0, 0, w, h), posts, SILVER, depth=2.5, gain=1.2, spec=0.55, gloss=20)
    relief(img, (0, 0, w, h), rail, SILVER, depth=3, gain=1.2, spec=0.6, gloss=20)
    for k in (-1, 0, 1, 2):
        gem(img, 32 + 64 * k, ARCH_SPRING - 14.5 + 1.0, 2.2, LAVENDER_STONE, bezel=1.0)
    return img.save("arch.png")


# The bottom trim, 128 x 16, repeating along: a moonsilver rail in rows TRIM_TOP to TRIM_BOTTOM, a jade vine twining
# along it (a fine stem crossing it twice a tile, small leaves alternating up and down). Clear above the vine.
TRIM_TOP, TRIM_BOTTOM = 8.0, 14.0


def trim():
    w, h = 128, 16

    def rail(x, y):
        if y < TRIM_TOP - 0.5 or y > TRIM_BOTTOM + 0.5:
            return 0.0, 0.0, 0.0
        t = (y - TRIM_TOP) / (TRIM_BOTTOM - TRIM_TOP)
        bead = math.exp(-((y - (TRIM_TOP + 1.2)) / 0.8) ** 2)
        hh = 0.3 + 0.2 * math.sin(clamp(t) * math.pi) + 0.1 * bead
        cav = 0.4 * math.exp(-((y - (TRIM_TOP + 2.4)) / 0.45) ** 2)
        return clamp(y - TRIM_TOP + 0.5) * clamp(TRIM_BOTTOM + 0.5 - y), hh, cav

    def stem_y(x):
        return 8.5 + 3.6 * math.sin(2 * math.pi * x / 64)

    leaves = []
    for k in range(-1, 9):
        x0 = 8 + 16 * k
        side = -1 if k % 2 == 0 else 1
        ax, ay = x0, stem_y(x0)
        ang = math.radians(-35 if side < 0 else 35)
        L = 6.5
        bx, by = ax + L * math.cos(ang), ay + L * math.sin(ang) + side * 1.5
        leaves.append(bezier((ax, ay), ((ax + bx) / 2 + 0.5, (ay + by) / 2 - side * 1.6), (bx, by), 12))

    def vine(x, y):
        best_c, best_h = 0.0, 0.0
        sy = stem_y(x)
        slope = 3.6 * 2 * math.pi / 64 * math.cos(2 * math.pi * x / 64)
        d = abs(y - sy) / math.sqrt(1 + slope * slope) - 0.75
        if d < 1:
            best_c, best_h = cover(d), 0.3 + 0.25 * clamp(-d / 0.75)
        for pts in leaves:
            if abs(x - pts[0][0]) > 9:
                continue
            dd, rib, _ = blade_at(x, y, pts, 2.1, 0.9)
            if cover(dd) > best_c:
                best_c, best_h = cover(dd), 0.25 + 0.3 * (1 - clamp(rib)) - 0.08 * math.exp(-(rib / 0.2) ** 2)
        return best_c, best_h, 0.0

    img = Image(w, h)
    relief(img, (0, 0, w, h), rail, SILVER, depth=3, gain=1.2, spec=0.55, gloss=20)
    shadow(img, (0, 0, w, h), lambda x, y: vine(x, y)[0], (0.6, 1.0), 0.8, 0.55, clip=True)
    relief(img, (0, 0, w, h), vine, JADE, depth=2.5, gain=1.2, spec=0.35, gloss=16)
    return img.save("trim.png")


# The crest by the title, 128 x 128: Elune's crescent in moonsilver (its horns up and to the right), a pale-blue moonstone
# glowing in its hollow, two kaldorei leaf blades sweeping out behind it either side; soft drop shadow. Nothing reaches
# its edges.
CREST_MOON = (58.0, 68.0, 40.0)
CREST_CUT = (74.0, 52.0, 35.0)
CREST_STONE = (62.0, 68.0, 11.5)


def crest():
    s = 128
    img = Image(s, s)
    mx, my, mr = CREST_MOON
    kx, ky, kr = CREST_CUT
    gx, gy, gr = CREST_STONE
    blades = [bezier((50, 114), (6, 100), (16, 28)), bezier((78, 114), (118, 102), (110, 34))]

    def moon_d(x, y):
        return max(sd_circle(x, y, mx, my, mr), -sd_circle(x, y, kx, ky, kr))

    def blade_fn(x, y):
        best = (0.0, 0.0, 0.0)
        for pts in blades:
            d, rib, t = blade_at(x, y, pts, 9.0, 0.8)
            c = cover(d)
            if c > best[0]:
                # A bevelled blade: its rib high, both edges low, fine side lines cut toward its tip.
                line = math.exp(-((((t * 14 + rib * 0.9) % 1.0) - 0.5) / 0.08) ** 2) * (rib > 0.25) * (rib < 0.85)
                best = (c, 0.2 + 0.45 * (1 - clamp(rib)) - 0.04 * line, 0.3 * line)
        return best

    def silhouette(x, y):
        return max(cover(moon_d(x, y)), blade_fn(x, y)[0], cover(sd_circle(x, y, gx, gy, gr + 1.5)))

    shadow(img, (0, 0, s, s), silhouette, (2.0, 3.0), 2.4, 0.5)
    relief(img, (0, 0, s, s), blade_fn, SILVER, depth=3.5, gain=1.2, spec=0.5, gloss=18, tone=lambda x, y: -0.05)
    shadow(img, (mx - mr - 2, my - mr - 2, mx + mr + 2, my + mr + 2), lambda x, y: cover(moon_d(x, y)), (1.6, 2.2), 1.6,
           0.5, clip=True)

    def moon_fn(x, y):
        d = moon_d(x, y)
        # Rounded across its width: highest along the middle of the crescent's band; a fine line engraved inside its
        # outer edge.
        hh = 0.2 + 0.5 * math.sqrt(clamp(-d / 7.0))
        g = abs(sd_circle(x, y, mx, my, mr - 4.5)) - 0.55
        g = max(g, -sd_circle(x, y, kx, ky, kr + 4.5))
        hh -= 0.07 * cover(g, 0.8)
        cav = 0.45 * cover(g, 0.8)
        return cover(d), hh, cav

    relief(img, (mx - mr - 2, my - mr - 2, mx + mr + 2, my + mr + 2), moon_fn, SILVER, depth=5, gain=1.25, spec=0.65,
           gloss=22, tone=lambda x, y: 0.04)
    # The moonstone's glow on the crescent and blades round it, then the stone.
    for y in range(int(gy - 30), int(gy + 30)):
        for x in range(int(gx - 30), int(gx + 30)):
            d = math.hypot(x + 0.5 - gx, y + 0.5 - gy) - gr
            i = y * s + x
            if d > 0:
                k = 0.45 * math.exp(-(d / 7.0) ** 2)
                if img.a[i] > 0:
                    img.add(i, PALE_BLUE, k * 0.5)
                img.over(i, PALE_BLUE, k * 0.7)
    gem(img, gx, gy, gr, MOONSTONE, bezel=1.6)
    return img.save("crest.png")


# A soft round glow, 128 x 128, white (tinted, added): moonlight round the crest; fades well before its edges.
def glow():
    c = 64

    def fn(x, y):
        r = math.hypot(x - c, y - c) / c
        return (math.exp(-(r / 0.42) ** 2) * 0.85 + 0.15 * math.exp(-(r / 0.16) ** 2)) * (1 - smoothstep(0.82, 0.98, r))

    return white(128, 128, fn).save("glow.png")


def plaque(w, h, name, field, edge_w, radius, glow_=0.0, inner_line=False, tone_shift=0.0, edge_shift=0.0,
           stud_x=0.0, stud=LAVENDER_STONE):
    """A plaque with rounded ends: a raised moonsilver edge round an enamel or stone field, lit from the top left; glow_
    lights its field from inside with lavender (a chosen tab); a small moonstone in each end cap if stud_x."""
    img = Image(w, h)
    cx, cy = w / 2, h / 2
    hw, hh = w / 2 - 0.3, h / 2 - 0.3
    grain = Noise(71, 32, 8)

    def edge(x, y):
        d = sd_box(x, y, cx, cy, hw, hh, radius)
        if d > 0.5 or d < -edge_w - 0.5:
            return 0.0, 0.0, 0.0
        t = -d
        k = edge_w * 0.45
        hgt = 0.2 + 0.3 * min(clamp(t / k), clamp((edge_w - t) / k))
        return cover(d) * clamp(edge_w + 0.5 + d), hgt, 0.0

    def inner(x, y):
        d = sd_box(x, y, cx, cy, hw - edge_w + 0.5, hh - edge_w + 0.5, max(1.0, radius - edge_w + 0.5))
        return cover(d), 0.3 - 0.1 * smoothstep(0, 6, -d), 0.0

    def tone(x, y):
        return tone_shift - 0.1 * (y - cy) / hh + 0.02 * grain.fbm(x / 6, y / 4, 2)

    relief(img, (0, 0, w, h), inner, field, depth=2, gain=1.0, spec=0.3, gloss=12, tone=tone)
    if glow_:
        for y in range(h):
            for x in range(w):
                u = (x + 0.5 - cx) / (hw * 0.85)
                v = (y + 0.5 - cy) / (hh * 0.9)
                g = glow_ * math.exp(-(u * u * 1.2 + v * v * 1.6)) * clamp(
                    -sd_box(x + 0.5, y + 0.5, cx, cy, hw - edge_w, hh - edge_w, max(1.0, radius - edge_w)) / 3)
                if g > 0.003:
                    img.over(y * w + x, LAVENDER, g)
    if inner_line:
        def line(x, y):
            d = sd_box(x, y, cx, cy, hw - edge_w - 2.5, hh - edge_w - 2.5, max(1.0, radius - edge_w - 2.5))
            return cover(abs(d) - 0.5), 0.4, 0.0
        relief(img, (0, 0, w, h), line, SILVER, depth=1.5, spec=0.5, tone=lambda x, y: edge_shift)
    relief(img, (0, 0, w, h), edge, SILVER, depth=3, gain=1.2, spec=0.6, gloss=20, tone=lambda x, y: edge_shift)
    if stud_x:
        for sx in (stud_x, w - stud_x):
            gem(img, sx, cy, 2.0, stud, bezel=1.0)
    return img.save(name)


def tabs():
    plaque(128, 32, "tab.png", VIOLET, 3.0, 12, tone_shift=-0.08, stud_x=8.5)
    plaque(128, 32, "tab_selected.png", VIOLET, 3.4, 12, glow_=0.5, inner_line=True, tone_shift=0.08, edge_shift=0.1,
           stud_x=8.5)


def buttons():
    plaque(128, 32, "button.png", VIOLET, 3, 7, tone_shift=0.0, stud_x=6.5)
    plaque(128, 32, "button_plain.png", TWILIGHT, 3, 7, tone_shift=0.0, stud_x=6.5, stud=MOONSTONE)
    plaque(128, 32, "button_danger.png", ROSE, 3, 7, tone_shift=-0.06, stud_x=6.5)


# A star mote, 32 x 32, white (tinted, added): a bright core, a soft halo, a faint four-point glint. Clear edges.
def mote():
    c = 16

    def fn(x, y):
        u, v = (x - c) / c, (y - c) / c
        r = math.hypot(u, v)
        glint = (math.exp(-(v / 0.045) ** 2) * math.exp(-(u / 0.5) ** 2)
                 + math.exp(-(u / 0.045) ** 2) * math.exp(-(v / 0.5) ** 2))
        a = math.exp(-(r / 0.11) ** 2) + 0.4 * math.exp(-(r / 0.32) ** 2) + 0.45 * glint
        return a * (1 - smoothstep(0.8, 0.97, r))

    return white(32, 32, fn).save("mote.png")


# --- The open: blooming like a moonlit flower -----------------------------------------------------------------------

# A moonflower petal seen from above, 128 x 256, in its own colours: its base at the bottom centre (PETAL_BASE_W wide on
# the bottom row), widening to PETAL_MAX_W at PETAL_MAX_Y, rounding to a soft point at PETAL_TIP_Y; pale lavender at the
# base to pearly white-silver at the tip, a faint central vein and fine side veins, a soft translucent edge, a luminous
# rim. Clear but at its bottom.
PETAL_BASE_W, PETAL_MAX_W, PETAL_MAX_Y, PETAL_TIP_Y = 20.0, 110.0, 102.0, 8.0


def petal_hw(y):
    s = (256 - y) / (256 - PETAL_TIP_Y)
    sp = (256 - PETAL_MAX_Y) / (256 - PETAL_TIP_Y)
    if s <= sp:
        t = s / sp
        return PETAL_BASE_W / 2 + (PETAL_MAX_W / 2 - PETAL_BASE_W / 2) * math.sin(t * math.pi / 2) ** 1.3
    u = clamp((s - sp) / (1 - sp))
    return PETAL_MAX_W / 2 * math.sqrt(max(0.0, 1 - u ** 2.2)) * (1 - u) ** 0.25


def petal():
    w, h = 128, 256
    cx = 64.0
    img = Image(w, h)
    sheen = Noise(81, 8, 16)
    base_col, tip_col = (0.66, 0.56, 0.90), (0.95, 0.95, 1.0)
    for y in range(h):
        yy = y + 0.5
        hw = petal_hw(yy)
        s = clamp((256 - yy) / (256 - PETAL_TIP_Y))
        for x in range(w):
            dx = x + 0.5 - cx
            d = abs(dx) - hw
            if d > 1 or yy < PETAL_TIP_Y - 1:
                continue
            a = 0.9 * smoothstep(0.5, -3.5, d)
            if a <= 0:
                continue
            col = mix(base_col, tip_col, s ** 0.75)
            q = abs(dx) / max(hw, 1)
            # Cupped: the left half a touch lighter (it faces the light), deeper toward the middle near the base.
            k = 1 + 0.05 * (-dx / max(hw, 1)) - 0.06 * (1 - q) * (1 - s) + 0.03 * sheen.fbm(x / 16, y / 16, 2)
            vein = 0.7 * math.exp(-(dx / 0.9) ** 2) * (1 - 0.6 * s)
            ph = (s * 11 - q * 1.6) % 1.0
            side = math.exp(-((ph - 0.5) / 0.05) ** 2) * smoothstep(0.08, 0.3, q) * (1 - smoothstep(0.7, 0.95, q))
            k -= 0.06 * vein + 0.035 * side
            col = (col[0] * k, col[1] * k * (1 - 0.02 * vein), col[2] * k)
            rim = 0.18 * math.exp(-((-d - 3.0) / 1.8) ** 2)
            col = mix(col, (1.0, 1.0, 1.0), rim)
            img.over(y * w + x, (clamp(col[0]), clamp(col[1]), clamp(col[2])), a)
    return img.save("petal.png")


# A wisp, 64 x 64, white (tinted, added): a bright soft core, a broad faint halo, slightly irregular. Clear edges.
def wisp():
    c = 32
    n = Noise(91, 8, 8)

    def fn(x, y):
        u, v = (x - c) / c, (y - c) / c
        r = math.hypot(u, v)
        ang = math.atan2(v, u)
        wob = 1 + 0.22 * n.at(4 + 4 * math.cos(ang), 4 + 4 * math.sin(ang))
        rr = r / wob
        a = math.exp(-(rr / 0.13) ** 2) + 0.45 * math.exp(-(rr / 0.3) ** 2) + 0.18 * math.exp(-(rr / 0.6) ** 2)
        return a * (1 - smoothstep(0.8, 0.97, r))

    return white(64, 64, fn).save("wisp.png")


# --- The close: fireflies and owl feathers under a crescent moon ----------------------------------------------------

# A firefly, 32 x 32, white (tinted, added): a tiny bright core, a soft halo. Clear edges.
def firefly():
    c = 16

    def fn(x, y):
        r = math.hypot(x - c, y - c) / c
        return (math.exp(-(r / 0.1) ** 2) + 0.45 * math.exp(-(r / 0.34) ** 2)) * (1 - smoothstep(0.8, 0.97, r))

    return white(32, 32, fn).save("firefly.png")


# An owl feather, 64 x 128, in its own colours: its quill down the middle (x FEATHER_X), the bare quill end at the bottom
# (from FEATHER_VANE_Y down), the vane from there to a rounded tip at FEATHER_TIP_Y, barred in soft warm grey-brown and
# cream, fine barbs, downy fluff by its base, soft edges. Clear but at its bottom.
FEATHER_X, FEATHER_VANE_Y, FEATHER_TIP_Y = 32.0, 106.0, 8.0


def feather():
    w, h = 64, 128
    img = Image(w, h)
    cx = FEATHER_X
    edge_n = Noise(101, 16, 32)
    fluff = Noise(102, 16, 32)
    cream, brown, dark = (0.84, 0.77, 0.64), (0.56, 0.46, 0.35), (0.36, 0.28, 0.21)
    L = FEATHER_VANE_Y - FEATHER_TIP_Y
    for y in range(h):
        yy = y + 0.5
        s = (FEATHER_VANE_Y - yy) / L
        for x in range(w):
            dx = x + 0.5 - cx
            i = y * w + x
            # The vane.
            if -0.12 < s < 1.02:
                sc = clamp(s)
                if sc < 0.5:
                    hw = 22 * math.sqrt(max(0.0, 1 - ((0.5 - sc) / 0.66) ** 2))
                else:
                    hw = 22 * math.sqrt(max(0.0, 1 - ((sc - 0.5) / 0.5) ** 2))
                hw *= 0.86 if dx < 0 else 1.0
                ad = abs(dx)
                barb_ph = (yy + ad * 0.75) / 2.6
                hw += 1.2 * edge_n.fbm(x / 4, yy / 6, 2) - 0.6 * smoothstep(0.85, 1.0, (barb_ph / 6) % 1.0)
                d = ad - hw
                down = smoothstep(0.22, 0.0, s)
                soft = 1.6 + 4.0 * down
                a = smoothstep(soft * 0.5, -soft, d)
                if s < 0:
                    a *= smoothstep(-0.12, 0.0, s)
                if down > 0:
                    a *= 1 - down * (0.55 - 0.45 * fluff.fbm(x / 5, yy / 5, 2))
                if a > 0.003:
                    band = 0.5 + 0.5 * math.sin((yy + ad * 0.3 + 2.0 * edge_n.at(x / 8, yy / 8)) / 13.0 * 2 * math.pi)
                    band = 0.15 + 0.7 * smoothstep(0.1, 0.9, band)
                    col = mix(brown, cream, band)
                    col = mix(col, dark, 0.35 * smoothstep(0.75, 1.0, s) * (1 - band))
                    col = mix(col, (0.80, 0.77, 0.72), 0.7 * down)
                    q = ad / max(hw, 1)
                    k = 1 + 0.08 * (dx < 0) * (1 - q) - 0.06 * q + 0.03 * math.sin(barb_ph * 2 * math.pi) * (1 - down)
                    k -= 0.1 * smoothstep(0.7, 1.0, q)
                    col = (col[0] * k, col[1] * k, col[2] * k)
                    img.over(i, col, a * 0.97)
            # The quill: from a fine tip to the bare end at the bottom.
            if yy > FEATHER_TIP_Y + 6:
                t = clamp((yy - FEATHER_TIP_Y) / (h - FEATHER_TIP_Y))
                qw = 0.5 + 1.1 * t
                d = abs(dx) - qw
                c = cover(d)
                if c > 0:
                    lit = 0.12 * (-dx / max(qw, 0.5))
                    bare = smoothstep(FEATHER_VANE_Y - 2, FEATHER_VANE_Y + 4, yy)
                    col = mix((0.90, 0.86, 0.76), (0.78, 0.70, 0.58), bare)
                    col = (clamp(col[0] + lit), clamp(col[1] + lit), clamp(col[2] + lit))
                    img.over(i, col, c * (0.95 - 0.1 * bare))
    return img.save("feather.png")


# The crescent moon, 256 x 256, white (tinted): the lit sliver on the left (MOON_C less MOON_CUT), its horns to the
# right, a soft luminous edge, faint shading and maria inside (alpha 0.75 to 1). Clear edges.
MOON_C = (124.0, 128.0, 98.0)
MOON_CUT = (160.0, 122.0, 92.0)


def moon():
    mx, my, mr = MOON_C
    kx, ky, kr = MOON_CUT
    maria = Noise(111, 8, 8)

    def fn(x, y):
        d1 = math.hypot(x - mx, y - my) - mr
        d2 = math.hypot(x - kx, y - ky) - kr
        limb = smoothstep(1.5, -1.5, d1)
        term = smoothstep(-2.0, 5.0, d2)
        body_a = limb * term
        inside = clamp(-d1 / 30) * clamp(d2 / 30)
        shade = 0.78 + 0.22 * math.sqrt(inside) - 0.07 * smoothstep(0.1, 0.6, maria.fbm(x / 32, y / 32, 3))
        halo = 0.22 * math.exp(-(max(0.0, d1) / 9.0) ** 2) * smoothstep(-25, 10, d2)
        r = math.hypot(x - 128, y - 128)
        return (body_a * shade + (1 - body_a) * halo) * (1 - smoothstep(118, 127, r))

    return white(256, 256, fn).save("moon.png")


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


def check():
    ok = True
    ok &= check_seam("body.png", across=False)
    ok &= check_seam("body.png", across=True)
    ok &= check_seam("arch.png", across=True)
    ok &= check_seam("trim.png", across=True)
    for name in ("crest.png", "glow.png", "mote.png", "wisp.png", "firefly.png", "moon.png"):
        ok &= check_edges(name)
    ok &= check_edges("petal.png", ("bottom",))
    ok &= check_edges("feather.png", ("bottom",))
    ok &= check_edges("arch.png", ("left", "right", "top"))
    return ok


MAKERS = [body, arch, trim, crest, glow, tabs, buttons, mote, petal, wisp, firefly, feather, moon]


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
