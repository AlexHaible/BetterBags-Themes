#!/usr/bin/env python3
# Makes the Races - Draenei theme's art (a BetterBags Next theme): the Exodar, a crashed naaru dimensional ship raised
# into a city of pale silver-violet hulls in sweeping curves and glowing blue-violet crystal; Shattrath of the
# artificers, master crystalworkers; the naaru, beings of golden-white Holy light inside rotating crystal fragments.
# A deep indigo-violet hull for the body, its plating in faint sweeping arcs; a silver rail down the inner side with
# faceted crystals growing from settings on it; a silver band along the top scalloped under, a glowing crystal at each
# scallop's low point; a silver trim with a violet inlay; a crest of a naaru's golden heart in a silver crescent and
# triangle with three violet crystals; a crystal cluster for a small bag's corners; violet enamel tabs and crystal,
# indigo and crimson-violet buttons edged in silver. For the open (crystals growing and refracting into the window, a
# holy chime): a crystal surface cut into facets, a tall crystal spike, a chime's ring, a ray. For the close (shattered
# into prismatic shards drawn up into a naaru-like light): a naaru. Everything is lit from the top left; metal is drawn
# as height fields and shaded, crystals as flat facets each lit by its own normal, with bright edges and an inner glow.
# Art in its own colours is drawn untinted; light (glow, mote, ring, ray, facet) is white, its shape in the alpha, so
# the theme tints it. Every random source is seeded: runs are byte-identical. Standard library only. Run from the
# addon's root:
#   python3 tools/next_draenei.py              (everything, then the checks)
#   python3 tools/next_draenei.py body spire   (only those)
import math
import os
import random
import struct
import sys
import zlib

OUT = os.path.join("textures", "next", "Draenei")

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




def dome(x, y, cx, cy, r, base=0.45, rise=0.45):
    """A rivet's head: coverage and height."""
    d = math.hypot(x - cx, y - cy)
    return cover(d - r), base + rise * math.sqrt(max(0.0, 1 - (d / r) ** 2)), 0.0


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

# The body's hull: very dark indigo-violet, low in contrast (rescaled at the end to average BODY_MEAN).
BODY_HULL = [(0.0, (0.035, 0.03, 0.07)), (0.3, (0.065, 0.055, 0.12)), (0.55, (0.09, 0.08, 0.16)),
             (0.8, (0.125, 0.11, 0.215)), (1.0, (0.19, 0.17, 0.31))]
BODY_MEAN = (0.09, 0.08, 0.16)
SILVER = [(0.0, (0.10, 0.09, 0.17)), (0.3, (0.31, 0.29, 0.42)), (0.55, (0.58, 0.56, 0.71)), (0.8, (0.81, 0.79, 0.91)),
          (1.0, (0.98, 0.97, 1.0))]
CRYSTAL = [(0.0, (0.07, 0.05, 0.26)), (0.3, (0.21, 0.19, 0.62)), (0.55, (0.40, 0.42, 0.90)), (0.8, (0.64, 0.72, 1.0)),
           (1.0, (0.93, 0.96, 1.0))]
VIOLET = [(0.0, (0.13, 0.03, 0.24)), (0.3, (0.34, 0.12, 0.58)), (0.55, (0.58, 0.32, 0.88)), (0.8, (0.80, 0.62, 1.0)),
          (1.0, (0.98, 0.93, 1.0))]
BLUE = [(0.0, (0.02, 0.08, 0.26)), (0.3, (0.08, 0.28, 0.64)), (0.55, (0.26, 0.56, 0.95)), (0.8, (0.58, 0.82, 1.0)),
        (1.0, (0.93, 0.98, 1.0))]
PALE = [(0.0, (0.20, 0.16, 0.44)), (0.3, (0.40, 0.38, 0.74)), (0.55, (0.62, 0.64, 0.94)), (0.8, (0.81, 0.85, 1.0)),
        (1.0, (0.97, 0.98, 1.0))]
GOLDLIGHT = [(0.0, (0.42, 0.25, 0.07)), (0.3, (0.76, 0.53, 0.18)), (0.55, (0.98, 0.83, 0.45)), (0.8, (1.0, 0.95, 0.76)),
             (1.0, (1.0, 1.0, 0.97))]
FRAGMENT = [(0.0, (0.20, 0.08, 0.32)), (0.3, (0.46, 0.26, 0.64)), (0.55, (0.76, 0.56, 0.84)), (0.8, (1.0, 0.84, 0.66)),
            (1.0, (1.0, 0.98, 0.90))]
ENAMEL = [(0.0, (0.05, 0.03, 0.11)), (0.3, (0.12, 0.07, 0.25)), (0.55, (0.21, 0.13, 0.40)), (0.8, (0.37, 0.27, 0.60)),
          (1.0, (0.74, 0.67, 0.94))]
PRIMARY = [(0.0, (0.05, 0.05, 0.20)), (0.3, (0.14, 0.16, 0.46)), (0.55, (0.27, 0.30, 0.72)), (0.8, (0.50, 0.55, 0.93)),
           (1.0, (0.86, 0.90, 1.0))]
INDIGO = [(0.0, (0.03, 0.03, 0.07)), (0.3, (0.07, 0.065, 0.15)), (0.55, (0.13, 0.12, 0.25)), (0.8, (0.25, 0.23, 0.40)),
          (1.0, (0.60, 0.57, 0.78))]
DANGER = [(0.0, (0.14, 0.01, 0.08)), (0.3, (0.35, 0.04, 0.18)), (0.55, (0.58, 0.10, 0.32)), (0.8, (0.80, 0.28, 0.50)),
          (1.0, (1.0, 0.72, 0.86))]
CRYSTAL_GLOW = (0.50, 0.62, 1.0)
VIOLET_GLOW = (0.70, 0.45, 1.0)
GOLD_GLOW = (1.0, 0.86, 0.55)
WHITE_GOLD = (1.0, 0.98, 0.90)
SHADE = (0.02, 0.01, 0.05)


# --- Draenic shapes -------------------------------------------------------------------------------------------------

def crystal_geom(bx, by, ang, length, hw, tip=0.3, base=0.0):
    """A crystal's shape: a six-sided prism seen side on, from (bx, by) along ang degrees (from up, clockwise) for length,
    hw either side of its axis, its last tip of the length a point, its first base of it a point too if base (a
    fragment) or cut flat. Returns geo(x, y) -> (signed distance, along, across, half width there)."""
    a = math.radians(ang)
    dx, dy = math.sin(a), -math.cos(a)
    px, py = math.cos(a), math.sin(a)
    tipl = max(1e-3, tip * length)
    u0 = length - tipl
    bl = base * length
    nt = math.sqrt(1 + (hw / tipl) ** 2)
    nb = math.sqrt(1 + (hw / bl) ** 2) if bl else 1.0

    def geo(x, y):
        rx, ry = x - bx, y - by
        u = rx * dx + ry * dy
        v = rx * px + ry * py
        if u > u0:
            w = hw * (length - u) / tipl
            ds = (abs(v) - w) / nt
        elif bl and u < bl:
            w = hw * u / bl
            ds = (abs(v) - w) / nb
        else:
            w = hw
            ds = abs(v) - w
        return max(ds, -u, u - length), u, v, w

    geo.axis, geo.perp, geo.u0, geo.bl, geo.length, geo.hw = (dx, dy), (px, py), u0, bl, length, hw
    geo.box = (min(bx, bx + dx * length) - hw - 2, min(by, by + dy * length) - hw - 2,
               max(bx, bx + dx * length) + hw + 2, max(by, by + dy * length) + hw + 2)
    return geo


def crystal(img, geo, mat, gain=1.25, core=0.5, core_col=None, edge=0.55, spec=0.7, gloss=26, alpha=0.97, tone=0.0,
            striate=0.0, cast=None, tilt=0.62, rise=0.1):
    """Draws a crystal (crystal_geom) as flat facets: three faces of the prism, each lit by its own normal, the tip's
    and a pointed base's faces tilted along it; a bright line along every facet's edge and its outline, a luminous core
    down its axis, a highlight where a face meets the half vector. cast: a shadow's (ox, oy, blur, strength)."""
    dx, dy = geo.axis
    px, py = geo.perp
    u0, bl, length = geo.u0, geo.bl, geo.length
    core_col = core_col or ramp(mat, 1.0)
    x0, y0, x1, y1 = geo.box
    if cast:
        ox, oy, bl_, st = cast
        shadow(img, geo.box, lambda x, y: cover(geo(x, y)[0]), (ox, oy), bl_, st, color=SHADE)
    x0, y0 = max(0, int(x0)), max(0, int(y0))
    x1, y1 = min(img.w, int(math.ceil(x1))), min(img.h, int(math.ceil(y1)))
    for y in range(y0, y1):
        for x in range(x0, x1):
            X, Y = x + 0.5, y + 0.5
            d, u, v, w = geo(X, Y)
            c = cover(d)
            if c <= 0:
                continue
            s = v / max(w, 0.3)
            if s < -0.5:
                na, no = -0.87, 0.5
            elif s > 0.5:
                na, no = 0.87, 0.5
            else:
                na, no = 0.0, 1.0
            nal = tilt if u > u0 else (-tilt if bl and u < bl else 0.0)
            nx, ny, nz = na * px + nal * dx, na * py + nal * dy, no
            ln = math.sqrt(nx * nx + ny * ny + nz * nz)
            nx, ny, nz = nx / ln, ny / ln, nz / ln
            diff = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
            t = 0.55 + (diff - LIGHT[2]) * gain + tone + rise * (u / length - 0.5)
            if striate:
                t -= striate * (0.5 + 0.5 * math.sin(u * 1.7 + math.sin(u * 0.31) * 2.0)) ** 6
            col = ramp(mat, t)
            # The luminous core along the axis, strongest a little below the tip.
            g = core * math.exp(-(v / (0.38 * max(w, 0.5) + 0.6)) ** 2) * (0.55 + 0.45 * math.sin(clamp(u / length) * math.pi))
            col = mix(col, core_col, clamp(g))
            # Bright facet edges: between the faces, where the tip begins, round the outline (lit side brighter).
            ef = math.exp(-((abs(v) - 0.5 * w) / 0.55) ** 2)
            et = math.exp(-((u - u0) / 0.55) ** 2) * (abs(s) < 1)
            eb = math.exp(-((u - bl) / 0.55) ** 2) * (abs(s) < 1) if bl else 0.0
            eo = math.exp(-(d / 0.65) ** 2) * (0.55 + 0.45 * clamp(-(na * px * LIGHT[0] + na * py * LIGHT[1]) * 2 + 0.5))
            e = edge * max(ef, et, eb, eo * 0.9)
            col = mix(col, (1.0, 1.0, 1.0), clamp(e))
            hv = max(0.0, nx * HALF[0] + ny * HALF[1] + nz * HALF[2])
            sp = spec * hv ** gloss
            col = (min(1, col[0] + sp), min(1, col[1] + sp), min(1, col[2] + sp))
            img.over(y * img.w + x, col, c * alpha)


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


def lens_d(x, y, cx, cy, a, b):
    """A vesica (a pointed oval, the intersection of two circles): a half width a across, b half height."""
    R = (a * a + b * b) / (2 * a)
    return max(math.hypot(x - (cx + R - a), y - cy), math.hypot(x - (cx - R + a), y - cy)) - R


def cabochon(img, cx, cy, r, mat=None, glow=0.0, glow_col=VIOLET_GLOW):
    """A small domed crystal in a thin silver bezel."""
    mat = mat or VIOLET
    if glow:
        glow_at(img, cx, cy, r * 1.6, glow, glow_col)
    rb = r + 1.2
    shadow(img, (cx - rb - 2, cy - rb - 2, cx + rb + 2, cy + rb + 2),
           lambda x, y: cover(math.hypot(x - cx, y - cy) - rb), (0.7, 1.0), 0.7, 0.5, clip=True)
    relief(img, (cx - rb - 2, cy - rb - 2, cx + rb + 2, cy + rb + 2),
           lambda x, y: (cover(math.hypot(x - cx, y - cy) - rb), 0.3 + 0.25 * clamp((rb - math.hypot(x - cx, y - cy)) / 1.2), 0.0),
           SILVER, depth=2.5, gain=1.2, spec=0.6, gloss=20)
    relief(img, (cx - r - 2, cy - r - 2, cx + r + 2, cy + r + 2), lambda x, y: dome(x, y, cx, cy, r, 0.3, 0.6), mat,
           depth=r * 0.8, gain=1.3, spec=0.9, gloss=30, ambient=0.05)


# --- Resting art ----------------------------------------------------------------------------------------------------

# The body, 256 x 256, opaque, tiled at its own size: a deep indigo-violet hull, its plating in faint sweeping bands
# (seams along gentle waves every 64 down, a curved cross seam every 256 along, staggered by 128 band to band), each plate a
# shade of its own, curved under the light; a faint soft violet light drifting over it. Rescaled at the end to average
# BODY_MEAN, so light text reads on it.
BAND = 64


def body():
    s = 256
    cloud = Noise(3101, 4, 4)
    fine = Noise(3102, 64, 64)
    mott = Noise(3103, 8, 8)
    shade = Noise(3104, 8, 8)
    img = Image(s, s)
    tau = 2 * math.pi

    def wave(x):
        return 14.0 * math.sin(tau * x / s) + 5.0 * math.sin(tau * 2 * x / s + 1.1)

    def plate(x, y):
        yy = y + wave(x) - 20
        k = int(math.floor(yy / BAND))
        f = yy / BAND - k
        xx = x + 18.0 * math.sin(tau * y / s + 0.7) - 128 * (k % 2) - 40
        m = int(math.floor(xx / 256))
        return k, m, f, min(f, 1 - f) * BAND, periodic_dist(xx, 256)

    def fn(x, y):
        k, m, f, da, db = plate(x, y)
        d = min(da, db)
        # Each plate curves a little under the light: higher toward its top edge; its seam a groove, the lower lip lit.
        hh = 0.5 + 0.03 * (0.5 - f) - 0.04 * smoothstep(2.2, 0.3, d)
        cav = 0.2 * smoothstep(1.0, 0.1, d)
        return 1.0, hh, cav

    def tone(x, y):
        k, m, f, da, db = plate(x, y)
        tile = shade.at((k % 4) * 2 + 0.5, (m % 2) * 4 + 0.5)
        return 0.018 * tile + 0.022 * cloud.fbm(x / 64, y / 64, 2) + 0.006 * fine.at(x / 4, y / 4)

    relief(img, (0, 0, s, s), fn, BODY_HULL, depth=6, gain=0.9, spec=0.05, gloss=10, cavity=0.55, tone=tone)
    # A faint violet light drifting over the hull.
    for y in range(s):
        for x in range(s):
            g = 0.10 * smoothstep(0.05, 0.75, mott.fbm(x / 32, y / 32, 3))
            if g > 0.002:
                img.over(y * s + x, (0.30, 0.18, 0.58), g)
    n = s * s
    mean = (sum(img.r) / n, sum(img.g) / n, sum(img.b) / n)
    k = [BODY_MEAN[c] / mean[c] for c in range(3)]
    img.r = [v * k[0] for v in img.r]
    img.g = [v * k[1] for v in img.g]
    img.b = [v * k[2] for v in img.b]
    print("  body mean RGB (%.3f, %.3f, %.3f), before rescale (%.3f, %.3f, %.3f)" % (
        sum(img.r) / n, sum(img.g) / n, sum(img.b) / n, mean[0], mean[1], mean[2]))
    return img.save("body.png")


# The spire, 32 x 256, repeating down the bag's inner side: a slim silver rail (RAIL_HALF either side of the middle,
# rounded, two fine flutes down it) with, at each of SPIRE_CLUSTERS, a pointed silver setting and a cluster of three
# faceted crystals growing out of it, up and out to either side. Clear beside it but for the crystals.
SPIRE_W, SPIRE_H, RAIL_HALF = 32, 256, 5.0
SPIRE_CLUSTERS = (64, 192)


def spire_crystals(cy):
    cx = SPIRE_W / 2
    return [(crystal_geom(cx - 1.0, cy + 5, -32, 25, 3.6, 0.34), VIOLET),
            (crystal_geom(cx + 1.0, cy + 5, 28, 21, 3.2, 0.36), BLUE),
            (crystal_geom(cx, cy + 4, -3, 34, 4.4, 0.3), CRYSTAL)]


def spire():
    w, h = SPIRE_W, SPIRE_H
    img = Image(w, h)
    cx = w / 2
    fine = Noise(3201, 8, 64)

    def rail_cov(x, y):
        return clamp(RAIL_HALF + 0.5 - abs(x - cx))

    shadow(img, (0, 0, w, h), rail_cov, (1.4, 0.0), 1.2, 0.4, color=SHADE)

    def rail(x, y):
        v = clamp((x - cx) / (RAIL_HALF + 0.5), -1, 1)
        hh = 0.55 * math.sqrt(max(0.0, 1 - v * v))
        fl = min(abs(v - 0.42), abs(v + 0.42))
        hh -= 0.06 * math.exp(-(fl / 0.09) ** 2)
        return rail_cov(x, y), hh, 0.25 * math.exp(-(fl / 0.09) ** 2)

    relief(img, (0, 0, w, h), rail, SILVER, depth=7, gain=1.15, spec=0.6, gloss=24,
           tone=lambda x, y: 0.03 * fine.fbm(x / 4, y / 8, 2) - 0.02)
    for cy in SPIRE_CLUSTERS:
        # A soft violet light round the cluster.
        glow_at(img, cx, cy - 6, 8.0, 0.32, VIOLET_GLOW, cut=15)

        def setting_d(x, y, cy=cy):
            return lens_d(x, y, cx, cy + 4, 7.5, 13.0)

        def setting(x, y, cy=cy):
            d = setting_d(x, y)
            inner = lens_d(x, y, cx, cy + 4, 4.0, 8.5)
            hh = 0.25 + 0.35 * clamp(-d / 3.0) - 0.12 * cover(inner, 1.5)
            return cover(d), hh, 0.4 * cover(inner, 1.5)

        for geo, mat in spire_crystals(cy):
            crystal(img, geo, mat, core=0.45, edge=0.5, cast=(0.8, 1.2, 0.8, 0.35))

        def cup(x, y, cy=cy):
            c, hh, cav = setting(x, y)
            return c * clamp(y - (cy + 1.5)), hh, cav

        shadow(img, (cx - 10, cy, cx + 10, cy + 20), lambda x, y: cup(x, y)[0], (1.0, 1.6), 1.0, 0.5, color=SHADE)
        relief(img, (cx - 10, cy - 12, cx + 10, cy + 20), cup, SILVER, depth=3.5, gain=1.25, spec=0.65, gloss=22)
        cabochon(img, cx, cy + 10, 2.0, BLUE)
    return img.save("spire.png")


# The arch along the top, 128 x 32, repeating along: a sweeping silver band from the top to its lower edge, which hangs
# in a shallow scallop every 64 (cusps at 0 and 64, ARCH_HIGH; low points at 32 and 96, ARCH_LOW), a raised rim along
# it and a violet-glowing inlay just above; a small blue crystal hangs, glowing, from each low point. Clear below.
ARCH_HIGH, ARCH_LOW = 8.0, 18.0


def arch_edge(x):
    t = ((x % 64) - 32) / 32
    return ARCH_HIGH + (ARCH_LOW - ARCH_HIGH) * (1 - t * t)


def arch():
    w, h = 128, 32
    img = Image(w, h)
    fine = Noise(3301, 32, 8)

    def band_cov(x, y):
        return clamp(arch_edge(x) + 0.5 - y)

    shadow(img, (0, 0, w, h), band_cov, (0.8, 1.8), 1.3, 0.45, color=SHADE)

    def band(x, y):
        e = arch_edge(x)
        if y > e + 1:
            return 0.0, 0.0, 0.0
        q = y / e
        hh = 0.38 + 0.08 * math.sin(clamp(q) * math.pi)
        # A raised rim along the lower edge, a groove above it (the inlay's), a fine line near the top.
        rim = e - y
        hh += 0.12 * math.exp(-((rim - 1.6) / 1.2) ** 2) - 0.12 * smoothstep(0.8, 0.0, rim)
        g = abs(rim - 4.6)
        hh -= 0.08 * math.exp(-(g / 0.8) ** 2)
        top = abs(y - 2.2)
        hh -= 0.04 * math.exp(-(top / 0.5) ** 2)
        cav = max(0.45 * math.exp(-(g / 0.8) ** 2), 0.3 * math.exp(-(top / 0.5) ** 2))
        return band_cov(x, y), hh, cav

    relief(img, (0, 0, w, h), band, SILVER, depth=4, gain=1.15, spec=0.55, gloss=22,
           tone=lambda x, y: 0.03 * fine.fbm(x / 8, y / 4, 2) - 0.03)
    # The violet inlay in the groove, glowing.
    for y in range(h):
        for x in range(w):
            X, Y = x + 0.5, y + 0.5
            e = arch_edge(X)
            g = abs(e - Y - 4.6)
            a = 0.85 * math.exp(-(g / 0.55) ** 2) + 0.25 * math.exp(-(g / 1.6) ** 2)
            if a > 0.003 and Y < e:
                img.over(y * w + x, VIOLET_GLOW, a)
                img.over(y * w + x, (0.95, 0.88, 1.0), 0.6 * math.exp(-(g / 0.35) ** 2))
    for cx in (32, 96):
        glow_at(img, cx, ARCH_LOW + 5, 3.6, 0.5, CRYSTAL_GLOW, cut=8.5)
        relief(img, (cx - 6, ARCH_LOW - 6, cx + 6, ARCH_LOW + 4),
               lambda x, y, cx=cx: (cover(lens_d(x, y, cx, ARCH_LOW - 1, 3.6, 4.2)),
                                    0.3 + 0.3 * clamp(-lens_d(x, y, cx, ARCH_LOW - 1, 3.6, 4.2) / 2), 0.0),
               SILVER, depth=3, gain=1.25, spec=0.65)
        crystal(img, crystal_geom(cx, ARCH_LOW - 1.5, 180, 11.5, 3.0, 0.5), BLUE, core=0.55, edge=0.55)
    return img.save("arch.png")


# The trim, 128 x 16, repeating along: a slim silver band, rounded rims top and bottom, a channel down its middle with
# a thin violet-glowing inlay, and a small blue crystal stud every 32.
def trim():
    w, h = 128, 16
    img = Image(w, h)
    fine = Noise(3401, 32, 4)
    cy = h / 2

    def band(x, y):
        a = abs(y - cy)
        hh = 0.42 + 0.1 * math.sin(clamp((a - 3.0) / 5.0) * math.pi) - 0.1 * smoothstep(3.6, 2.4, a)
        return 1.0, hh, 0.35 * math.exp(-((a - 2.9) / 0.5) ** 2)

    relief(img, (0, 0, w, h), band, SILVER, depth=3, gain=1.15, spec=0.5, gloss=20,
           tone=lambda x, y: 0.03 * fine.fbm(x / 6, y / 3, 2) - 0.08)
    for y in range(h):
        for x in range(w):
            g = abs(y + 0.5 - cy)
            a = 0.9 * math.exp(-(g / 0.7) ** 2) + 0.3 * math.exp(-(g / 2.0) ** 2) * (g < 3.2)
            if a > 0.003:
                img.over(y * w + x, VIOLET_GLOW, a)
                img.over(y * w + x, (0.96, 0.9, 1.0), 0.55 * math.exp(-(g / 0.4) ** 2))
    for sx in (16, 48, 80, 112):
        glow_at(img, sx, cy, 3.0, 0.45, CRYSTAL_GLOW, cut=7)

        def stud(x, y, sx=sx):
            u, v = abs(x - sx), abs(y - cy)
            d = (u / 4.5 + v / 3.2 - 1) * 2.6
            return cover(d), 0.3 + 0.4 * clamp(-d / 2.6), 0.0

        relief(img, (sx - 6, 0, sx + 6, h), stud, BLUE, depth=3, gain=1.35, spec=0.85, gloss=30, ambient=0.05)
    return img.save("trim.png")


# The crest, 128 x 128: the naaru's heart, a faceted golden-white eight-pointed star (STAR_LONG and STAR_SHORT out from
# its middle at CREST_STAR), haloed in light, in a silver setting: an upward triangle band (its corners CREST_TRI out
# from CREST_C) crossed by a crescent cradling the star; a small violet crystal at each of the triangle's corners
# pointing out. Nothing reaches its edges.
CREST_C = (64.0, 66.0)
CREST_TRI = 43.0
CREST_STAR = (64.0, 61.0)
STAR_LONG, STAR_SHORT, STAR_IN = 24.0, 14.0, 6.5


def star_points(cx, cy, long_, short, inner, n=8, rot=0.0):
    pts = []
    for k in range(n * 2):
        a = math.radians(rot + 180.0 * k / n)
        r = inner if k % 2 else (long_ if (k // 2) % 2 == 0 else short)
        pts.append((cx + r * math.sin(a), cy - r * math.cos(a)))
    return pts


def crest():
    s = 128
    img = Image(s, s)
    cx, cy = CREST_C
    tri = [(cx + CREST_TRI * math.sin(math.radians(a)), cy - CREST_TRI * math.cos(math.radians(a))) for a in (0, 120, 240)]
    fine = Noise(3501, 16, 16)

    def tri_d(x, y):
        return abs(sd_poly(x, y, tri)) - 3.0

    def cres_d(x, y):
        return max(math.hypot(x - cx, y - (cy + 2)) - 30.0, -(math.hypot(x - cx, y - (cy - 6)) - 27.5))

    vert = []
    for a in (0, 120, 240):
        ux, uy = math.sin(math.radians(a)), -math.cos(math.radians(a))
        vert.append(crystal_geom(cx + ux * (CREST_TRI - 6), cy + uy * (CREST_TRI - 6), a, 19, 4.6, 0.42))

    def setting_cov(x, y):
        return max(cover(tri_d(x, y)), cover(cres_d(x, y)))

    shadow(img, (0, 0, s, s), lambda x, y: max(setting_cov(x, y), max(cover(g(x, y)[0]) for g in vert)), (1.8, 2.6),
           2.0, 0.5, color=SHADE)

    def tri_fn(x, y):
        d = tri_d(x, y)
        a = clamp(-d / 3.5)
        return cover(d), 0.25 + 0.4 * math.sqrt(max(0.0, 1 - (1 - a) ** 2)), 0.0

    # A deep indigo enamel inside the triangle, so the heart's light reads against it.
    relief(img, (0, 0, s, s), lambda x, y: (cover(sd_poly(x, y, tri) + 1.0), 0.3 + 0.1 * clamp(-sd_poly(x, y, tri) / 12), 0.0),
           ENAMEL, depth=3, gain=1.0, spec=0.3, gloss=20, tone=lambda x, y: -0.12 + 0.03 * fine.fbm(x / 4, y / 4, 2))
    relief(img, (0, 0, s, s), tri_fn, SILVER, depth=4, gain=1.25, spec=0.6, gloss=22,
           tone=lambda x, y: 0.03 * fine.fbm(x / 4, y / 4, 2))
    shadow(img, (20, 20, 108, 108), lambda x, y: cover(cres_d(x, y)), (1.2, 1.8), 1.2, 0.55, clip=True)

    def cres_fn(x, y):
        d = cres_d(x, y)
        inner = abs(math.hypot(x - cx, y - (cy + 2)) - 25.0)
        return cover(d), 0.25 + 0.35 * clamp(-d / 4.0) - 0.06 * math.exp(-(inner / 0.6) ** 2), \
            0.4 * math.exp(-(inner / 0.6) ** 2) * cover(d + 2)

    relief(img, (20, 20, 108, 108), cres_fn, SILVER, depth=4, gain=1.25, spec=0.65, gloss=22,
           tone=lambda x, y: 0.03 * fine.fbm(x / 4, y / 4, 2) + 0.03)
    # A violet line along the crescent's groove, glowing faintly.
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5, y + 0.5
            if cres_d(X, Y) < -1.5:
                g = abs(math.hypot(X - cx, Y - (cy + 2)) - 25.0)
                img.over(y * s + x, VIOLET_GLOW, 0.8 * math.exp(-(g / 0.6) ** 2))
    for g in vert:
        bx = g.box
        glow_at(img, (bx[0] + bx[2]) / 2, (bx[1] + bx[3]) / 2, 7.0, 0.3, VIOLET_GLOW, cut=16)
    for g in vert:
        crystal(img, g, VIOLET, core=0.5, edge=0.55, cast=(1.0, 1.4, 1.0, 0.4))
    # The naaru's heart: a halo, then the faceted star, then a white-hot middle.
    sx, sy = CREST_STAR
    glow_at(img, sx, sy, 15.0, 0.55, GOLD_GLOW, cut=36)
    glow_at(img, sx, sy, 7.0, 0.5, WHITE_GOLD, cut=20)
    pts = star_points(sx, sy, STAR_LONG, STAR_SHORT, STAR_IN)

    def star(x, y):
        d = sd_poly(x, y, pts)
        r = math.hypot(x - sx, y - sy)
        # A faceted pyramid: each point's height from the ridge down its middle (its distance in), plus a rise in.
        return cover(d), 0.22 * clamp(-d / 4.0) + 0.2 * clamp(1 - r / STAR_LONG), 0.0

    relief(img, (sx - 28, sy - 28, sx + 28, sy + 28), star, GOLDLIGHT, depth=14, gain=1.0, spec=0.5, gloss=18,
           ambient=0.06)
    glow_at(img, sx, sy, 3.5, 0.75, (1.0, 1.0, 0.98), cut=9)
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


# The cluster, 64 x 64, for a small bag's corners: three faceted crystals growing up and right from a silver setting in
# the bottom left corner (which it may touch; nothing else reaches an edge).
def cluster_crystals():
    return [(crystal_geom(9, 57, 62, 40, 6.0, 0.3), BLUE),
            (crystal_geom(7, 55, 16, 38, 5.5, 0.3), VIOLET),
            (crystal_geom(9, 55, 38, 52, 7.5, 0.28), CRYSTAL)]


def cluster():
    s = 64
    img = Image(s, s)
    glow_at(img, 26, 36, 14.0, 0.32, VIOLET_GLOW, cut=34)
    for geo, mat in cluster_crystals():
        crystal(img, geo, mat, core=0.5, edge=0.55, cast=(1.2, 1.6, 1.2, 0.4))

    def base_d(x, y):
        return lens_d(x, y, 4.0, 60.0, 14.0, 7.0)

    shadow(img, (0, 44, 24, 64), lambda x, y: cover(base_d(x, y)), (1.0, 1.4), 1.0, 0.5, color=SHADE)
    relief(img, (0, 46, 22, 64), lambda x, y: (cover(base_d(x, y)), 0.25 + 0.35 * clamp(-base_d(x, y) / 3.0), 0.0),
           SILVER, depth=3.5, gain=1.25, spec=0.65, gloss=22)
    cabochon(img, 8.0, 59.0, 2.0, BLUE)
    return img.save("cluster.png")


def plaque(w, h, name, field, edge_w=3.0, radius=6.0, tone_shift=0.0, edge_shift=0.0, glow_=0.0, gold=0.0,
           stud_x=6.5, enamel=False, stud_mat=None):
    """A plaque: rounded ends, a raised silver edge round a field (indigo metal or enamel), lit from the top left, a small
    crystal stud at each end (in its 12-unit end caps); glow_ lights its field with crystal blue from inside, gold lights
    its edge gold-white (a chosen tab)."""
    img = Image(w, h)
    cx, cy = w / 2, h / 2
    hw, hh = w / 2 - 0.3, h / 2 - 0.3
    grain = Noise(3801, 32, 8)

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
        return tone_shift - 0.1 * (y - cy) / hh + (0.0 if enamel else 0.02 * grain.fbm(x / 6, y / 4, 2))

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
                    img.over(y * w + x, CRYSTAL_GLOW, g)
    # The edge's shadow inside the field.
    for y in range(h):
        for x in range(w):
            d = -sd_box(x + 0.5, y + 0.5, cx, cy, hw - edge_w, hh - edge_w, max(1.0, radius - edge_w * 0.6))
            if 0 < d < 3:
                img.darken(y * w + x, 0.35 * (1 - d / 3) * (0.5 + 0.5 * clamp(1 - (y - cy + hh) / 8)))
    relief(img, (0, 0, w, h), edge, SILVER, depth=3, gain=1.2, spec=0.6, gloss=20, tone=lambda x, y: edge_shift)
    if gold:
        # Gold-white light along the edge, brightest at the top left, a little spilling into the field.
        for y in range(h):
            for x in range(w):
                d = -sd_box(x + 0.5, y + 0.5, cx, cy, hw, hh, radius)
                if d < 0:
                    continue
                g = gold * (0.75 * math.exp(-((d - edge_w * 0.5) / 1.1) ** 2) + 0.3 * math.exp(-((d - edge_w) / 3.0) ** 2))
                g *= 0.55 + 0.45 * clamp(1 - (x / w) * 0.8 - (y / h) * 0.4)
                if g > 0.003:
                    img.over(y * w + x, GOLD_GLOW, clamp(g))
    if stud_x:
        for rx in (stud_x, w - stud_x):
            cabochon(img, rx, cy, 2.2, stud_mat or VIOLET)
    return img.save(name)


def tabs():
    plaque(128, 32, "tab.png", ENAMEL, 2.6, 12, tone_shift=-0.06, stud_x=8.5, enamel=True)
    plaque(128, 32, "tab_selected.png", ENAMEL, 3.0, 12, tone_shift=0.08, edge_shift=0.08, glow_=0.42, gold=0.55,
           stud_x=8.5, enamel=True, stud_mat=BLUE)


def buttons():
    plaque(128, 32, "button.png", PRIMARY, 3.0, 6, tone_shift=-0.06, stud_x=6.5, enamel=True, stud_mat=BLUE)
    plaque(128, 32, "button_plain.png", INDIGO, 3.0, 6, tone_shift=0.0, stud_x=6.5)
    plaque(128, 32, "button_danger.png", DANGER, 3.0, 6, tone_shift=-0.05, stud_x=6.5, enamel=True)


# A star mote, 32 x 32, white (tinted, added): a soft bright core, a faint six-pointed glint. Nothing reaches its edges.
def mote():
    s = 32
    img = Image(s, s, (1.0, 1.0, 1.0, 0.0))
    c = s / 2
    for y in range(s):
        for x in range(s):
            px, py = x + 0.5 - c, y + 0.5 - c
            r = math.hypot(px, py)
            a = math.exp(-(r / 2.0) ** 2) + 0.4 * math.exp(-(r / 5.0) ** 2)
            for k in range(6):
                ang = math.radians(90 + 60 * k)
                ax, ay = math.cos(ang), math.sin(ang)
                along = px * ax + py * ay
                if along <= 0:
                    continue
                across = -px * ay + py * ax
                L = 13.0 if k % 3 == 0 else 9.5
                fall = clamp(1 - along / L) ** 1.4
                a += 0.55 * math.exp(-(across / (0.5 + 0.35 * fall)) ** 2) * fall
            a *= 1 - smoothstep(13.0, 15.0, r)
            img.over(y * s + x, (1, 1, 1), clamp(a))
    return img.save("mote.png")


# --- The open: crystals grow and refract into the window ------------------------------------------------------------

# A crystal surface, 256 x 256, white-ish (tinted in hues per facet, stretched over the whole bag): mostly white,
# values FACET_RANGE, with soft refraction streaks at two angles and a few faint straight inner lines (a dark line
# with a bright refraction beside it); alpha about 0.9. Opaque-ish to every edge.
FACET_RANGE = (0.7, 1.0)


def facet():
    s = 256
    img = Image(s, s)
    n1 = Noise(3901, 32, 32)
    n2 = Noise(3902, 32, 32)
    soft = Noise(3903, 8, 8)
    rng = random.Random(3904)
    lines = []
    for _ in range(9):
        a = rng.uniform(0, math.pi)
        lines.append((math.cos(a), math.sin(a), rng.uniform(-150, 150), rng.uniform(0.06, 0.11)))
    c1, s1 = math.cos(0.5), math.sin(0.5)
    c2, s2 = math.cos(2.1), math.sin(2.1)
    for y in range(s):
        for x in range(s):
            X, Y = x + 0.5 - s / 2, y + 0.5 - s / 2
            u1, v1 = X * c1 + Y * s1, -X * s1 + Y * c1
            u2, v2 = X * c2 + Y * s2, -X * s2 + Y * c2
            v = 0.88 + 0.07 * soft.fbm(x / 32, y / 32, 2)
            v += 0.09 * n1.fbm(u1 / 60, v1 / 4, 2) + 0.06 * n2.fbm(u2 / 50, v2 / 3, 2)
            for lx, ly, off, k in lines:
                d = X * lx + Y * ly - off
                v -= k * math.exp(-(d / 0.6) ** 2)
                v += k * 0.8 * math.exp(-((d - 1.6) / 1.0) ** 2)
            v = clamp(v, *FACET_RANGE)
            a = 0.88 + 0.06 * (v - 0.85)
            i = y * s + x
            img.r[i] = img.g[i] = img.b[i] = v
            img.a[i] = a
    return img.save("facet.png")


# A crystal spike, 64 x 256, in its own colours: a six-sided prism seen side on, its base SPIKE_HALF either side of the
# middle cut flat on the bottom edge, its point at SPIKE_TIP; pale blue-violet, bright facet edges, a luminous core,
# faint growth lines across its faces. Clear but for its bottom.
SPIKE_HALF, SPIKE_TIP, SPIKE_TIPLEN = 15.0, 10.0, 58.0


def spike():
    w, h = 64, 256
    img = Image(w, h)
    L = h - SPIKE_TIP
    geo = crystal_geom(w / 2, h, 0, L, SPIKE_HALF, SPIKE_TIPLEN / L)
    crystal(img, geo, PALE, gain=1.1, core=0.45, core_col=(0.80, 0.86, 1.0), edge=0.6, spec=0.5, striate=0.03,
            tone=-0.08, tilt=0.38, rise=0.3)
    return img.save("crystal.png")


# A chime's ripple, 256 x 256, white: a thin bright ring at RING_R with a soft halo either side. Clear edges.
RING_R = 100.0


def ring():
    s = 256
    img = Image(s, s, (1.0, 1.0, 1.0, 0.0))
    c = s / 2
    for y in range(s):
        for x in range(s):
            r = math.hypot(x + 0.5 - c, y + 0.5 - c)
            d = r - RING_R
            a = 0.9 * math.exp(-(d / 2.2) ** 2) + 0.3 * math.exp(-(d / 8.0) ** 2) + 0.1 * math.exp(-(d / 16.0) ** 2) * (d < 0)
            a *= 1 - smoothstep(118, 126, r)
            img.over(y * s + x, (1, 1, 1), clamp(a))
    return img.save("ring.png")


# A light ray, 64 x 256, white: rooted at the bottom middle (open there), soft across, narrowing and fading to nothing
# at the top.
def ray():
    w, h = 64, 256
    img = Image(w, h, (1.0, 1.0, 1.0, 0.0))
    cx = w / 2
    for y in range(h):
        for x in range(w):
            t = 1 - (y + 0.5) / h
            sig = 9.0 * (1 - 0.65 * t)
            dx = x + 0.5 - cx
            a = (0.85 * math.exp(-(dx / sig) ** 2) + 0.45 * math.exp(-(dx / (sig * 0.3)) ** 2)) * (1 - t) ** 1.5
            a *= 1 - smoothstep(0.9, 0.99, t)
            img.over(y * w + x, (1, 1, 1), clamp(a))
    return img.save("ray.png")


# --- The close: shattered and drawn up into the light ----------------------------------------------------------------

# A naaru, 256 x 256, in its own colours: a brilliant golden-white core (NAARU_CORE radius, white hot in its middle),
# a soft golden halo, faint rays between NAARU_FRAGS faceted violet-gold fragments, each pointed both ends, evenly
# round a circle at NAARU_RING, each tilted a little off the radial. Clear edges.
NAARU_CORE, NAARU_RING, NAARU_FRAGS = 20.0, 80.0, 8


def naaru():
    s = 256
    img = Image(s, s)
    c = s / 2
    for y in range(s):
        for x in range(s):
            px, py = x + 0.5 - c, y + 0.5 - c
            r = math.hypot(px, py)
            a = 0.5 * math.exp(-(r / 42.0) ** 2) + 0.22 * math.exp(-(r / 78.0) ** 2)
            # Faint rays between the fragments.
            ang = math.atan2(px, -py) / (2 * math.pi) * NAARU_FRAGS
            k = abs(((ang) % 1.0) - 0.5) * 2 * math.pi * r / NAARU_FRAGS
            a += 0.16 * math.exp(-(k / (2.0 + r * 0.04)) ** 2) * clamp(1 - r / 112) * clamp(r / 20)
            a *= 1 - smoothstep(104, 124, r)
            img.over(y * s + x, GOLD_GLOW, clamp(a))
    frags = []
    for k in range(NAARU_FRAGS):
        a = 360.0 * k / NAARU_FRAGS
        ux, uy = math.sin(math.radians(a)), -math.cos(math.radians(a))
        L = 44.0 if k % 2 == 0 else 36.0
        tilt = 18.0 if k % 2 == 0 else -14.0
        ta = math.radians(a + tilt)
        tx, ty = math.sin(ta), -math.cos(ta)
        mx, my = c + ux * NAARU_RING, c + uy * NAARU_RING
        frags.append(crystal_geom(mx - tx * L / 2, my - ty * L / 2, a + tilt, L, 10.5 if k % 2 == 0 else 8.5, 0.36, 0.3))
    for g in frags:
        bx = g.box
        glow_at(img, (bx[0] + bx[2]) / 2, (bx[1] + bx[3]) / 2, 13.0, 0.35, (0.85, 0.62, 1.0), cut=26)
    for g in frags:
        crystal(img, g, FRAGMENT, gain=1.3, core=0.55, core_col=(1.0, 0.95, 0.82), edge=0.6)
    # The core: gold at its rim, white hot in the middle.
    for y in range(s):
        for x in range(s):
            r = math.hypot(x + 0.5 - c, y + 0.5 - c)
            if r > NAARU_CORE + 14:
                continue
            col = mix((1.0, 1.0, 0.98), (1.0, 0.82, 0.42), smoothstep(NAARU_CORE * 0.3, NAARU_CORE + 4, r))
            a = clamp(1 - smoothstep(NAARU_CORE - 4, NAARU_CORE + 12, r) * 1.0) * 0.95 + 0.05 * (r < NAARU_CORE)
            img.over(y * s + x, col, clamp(a))
    glow_at(img, c, c, 9.0, 0.7, (1.0, 1.0, 1.0), cut=24)
    return img.save("naaru.png")


def check():
    ok = True
    ok &= check_seam("body.png", across=False)
    ok &= check_seam("body.png", across=True)
    ok &= check_seam("spire.png", across=False)
    ok &= check_seam("arch.png", across=True)
    ok &= check_seam("trim.png", across=True)
    for name in ("crest.png", "glow.png", "mote.png", "ring.png", "naaru.png"):
        ok &= check_edges(name)
    ok &= check_edges("crystal.png", ("bottom",))
    ok &= check_edges("ray.png", ("bottom",))
    ok &= check_edges("spire.png", ("top", "bottom"))
    ok &= check_edges("arch.png", ("left", "right", "top"))
    ok &= check_edges("cluster.png", ("bottom", "left"))
    return ok


MAKERS = [body, spire, arch, trim, crest, glow, cluster, tabs, buttons, mote, facet, spike, ring, ray, naaru]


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
