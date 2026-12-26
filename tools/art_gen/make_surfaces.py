"""Make the dungeon's surfaces: fitted stone, floor slabs, ceiling stone, wood, the
hall's inlaid marble floor, the round rooms' paving, the woven rug, the cloud sea and
the night sky.

Why: the first pictures (make_textures.py) were flat drawings, so the walls looked
painted on. Here every surface is first a small landscape of heights (blocks, joints,
chips, planks, threads); its colour, its dark joints and its light-catching relief all
come from those same heights, so they agree with each other, as on real stone. All of
it is made by this code; nothing is downloaded or drawn by hand (owner, 2026-11-17).

usage: python tools/art_gen/make_surfaces.py [name ...]
writes: game/assets/textures/<name>.png (colour) and <name>_n.png, which holds the
relief: red and green = the slope across and up, blue = how open the spot is (joints
and corners are dark).
"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
from scipy.spatial import cKDTree

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "game", "assets", "textures")


# ---------- small tools ----------

def noise(shape, lo, hi, seed, power=1.0):
    """Seamless noise with features between lo and hi waves across the picture, -1..1."""
    r = np.random.default_rng(seed)
    f = np.fft.fft2(r.standard_normal(shape))
    fy = np.fft.fftfreq(shape[0])[:, None] * shape[0]
    fx = np.fft.fftfreq(shape[1])[None, :] * shape[1]
    k = np.sqrt(fx * fx + fy * fy)
    amp = np.where((k >= lo) & (k <= hi), 1.0 / np.maximum(k, 1e-6) ** power, 0.0)
    n = np.real(np.fft.ifft2(f * amp))
    return n / (np.abs(n).max() + 1e-9)


def edt_wrap(mask):
    """Distance to the nearest False, going round the picture's edges."""
    h, w = mask.shape
    p = 160
    big = np.pad(mask, p, mode="wrap")
    return nd.distance_transform_edt(big)[p:p + h, p:p + w]


def blur(a, s):
    return nd.gaussian_filter(a, s, mode="wrap")


def smooth(a, lo, hi):
    t = np.clip((a - lo) / (hi - lo), 0, 1)
    return t * t * (3 - 2 * t)


def relief(height, strength, cavity=1.0, wide=9.0):
    """The relief picture from heights in pixels."""
    gx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * 0.5 * strength
    gy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * 0.5 * strength
    inv = 1.0 / np.sqrt(gx * gx + gy * gy + 1.0)
    nx, ny = -gx * inv, gy * inv      # green points up the picture
    occ = np.clip(1.0 - cavity * np.maximum(blur(height, wide) - height, 0) / wide
                  - cavity * 0.6 * np.maximum(blur(height, wide * 0.3) - height, 0) / (wide * 0.3), 0.0, 1)
    return np.dstack([nx * 0.5 + 0.5, ny * 0.5 + 0.5, occ])


def save(name, arr):
    img = Image.fromarray((np.clip(arr, 0, 1) * 255 + 0.5).astype(np.uint8))
    img.save(os.path.join(OUT, name + ".png"), optimize=True)
    print("wrote", name, img.size)


def tint(base, colour_lo, colour_hi):
    lo, hi = np.array(colour_lo) / 255.0, np.array(colour_hi) / 255.0
    return lo + (hi - lo) * base[..., None]


def blocks_height(label, joint, radius, bevel):
    """Rounded, pillow-shaped blocks from a picture of block numbers.
    Gives the rounded edge distance in pixels and a 0..1 pillow height."""
    edge = np.zeros(label.shape, bool)
    for ax in (0, 1):
        edge |= label != np.roll(label, 1, ax)
    d = edt_wrap(~edge)
    core = d > joint + radius
    out = edt_wrap(~core)
    sd = radius - out
    sd = np.where(core, radius + (d - joint - radius), sd)
    t = np.clip(sd / bevel, 0, 1)
    return sd, np.sqrt(np.clip(1 - (1 - t) ** 2, 0, 1))


def cracks(S, seed, count, inside, label):
    """Thin, jagged cracks that run in from a stone's edge and die out."""
    r = np.random.default_rng(seed)
    big = Image.new("L", (S * 2, S * 2), 0)
    d = ImageDraw.Draw(big)
    edge = np.argwhere((inside > 0.2) & (inside < 0.6))
    for _ in range(count):
        y, x = edge[r.integers(len(edge))].astype(float)
        home = label[int(y), int(x)]
        a = r.uniform(0, 2 * np.pi)
        for _try in range(24):      # start by heading into the stone
            if label[int(y + np.sin(a) * 26) % S, int(x + np.cos(a) * 26) % S] == home and inside[int(y + np.sin(a) * 26) % S, int(x + np.cos(a) * 26) % S] > 0.9:
                break
            a = r.uniform(0, 2 * np.pi)
        n = r.integers(5, 13)
        for k in range(n):
            a += r.normal() * 0.55
            q = r.uniform(6, 15)
            x2, y2 = x + np.cos(a) * q, y + np.sin(a) * q
            if not (0 <= x2 < S and 0 <= y2 < S) or label[int(y2), int(x2)] != home:
                break
            d.line([(x * 2, y * 2), (x2 * 2, y2 * 2)], fill=int(255 * (1 - k / n) ** 0.6), width=3 if k < n * 0.4 else 2)
            if r.random() < 0.16 and k > 1:
                b = a + r.choice([-1, 1]) * r.uniform(0.6, 1.1)
                d.line([(x2 * 2, y2 * 2), ((x2 + np.cos(b) * q) * 2, (y2 + np.sin(b) * q) * 2)], fill=120, width=2)
            x, y = x2, y2
    return np.asarray(big.resize((S, S), Image.LANCZOS)) / 255.0


# ---------- the walls: fitted stones, no two alike ----------

def stone():
    S = 1024
    r = np.random.default_rng(12)
    label = np.zeros((S, S), np.int32)
    ys = np.arange(S)[:, None] * np.ones((1, S))
    xs = np.ones((S, 1)) * np.arange(S)[None, :]
    wob_y = noise((S, S), 1, 5, 3) * 15
    wob_x = noise((S, S), 1, 6, 4) * 13
    y, x = (ys + wob_y) % S, (xs + wob_x) % S
    rows = np.array([0.185, 0.15, 0.19, 0.14, 0.175, 0.16])
    edges = np.concatenate([[0], np.cumsum(rows / rows.sum())]) * S
    n = 1
    prev = None
    for i in range(6):
        k = [4, 5, 4, 5, 4, 5][i]
        for _ in range(200):       # upright joints never line up with the row before
            w = r.uniform(0.7, 1.35, k)
            cuts = (np.cumsum(w / w.sum()) * S + r.uniform(0, S)) % S
            if prev is None or min(min(abs(a - b), S - abs(a - b)) for a in cuts for b in prev) > 34:
                break
        prev = cuts
        cuts = np.sort(cuts)
        band = (y >= edges[i]) & (y < edges[i + 1])
        lean = (y - edges[i]) / (edges[i + 1] - edges[i]) - 0.5
        idx = np.zeros((S, S), int)
        for j, c in enumerate(cuts):
            idx += ((x + lean * r.uniform(-26, 26)) >= c)
        idx %= k
        label[band] = (n + idx)[band]
        n += k
    sd, pillow = blocks_height(label, 2.6, 24, 42)
    per = r.random((n + 1, 6))
    P = per[label]
    lumps = noise((S, S), 3, 14, 8) * 0.5 + noise((S, S), 14, 60, 9, 1.2) * 0.35
    grain = noise((S, S), 60, 400, 10, 0.6)
    chips = np.clip(noise((S, S), 10, 46, 14, 0.8) - 0.33, 0, 1) * 2.4
    pits = smooth(noise((S, S), 60, 200, 15, 0.2), 0.42, 0.75)
    inside = smooth(sd, 0, 10)
    h = pillow * 15 + (lumps * 5.0 + P[..., 0] * 5) * inside
    h -= chips * 5 * smooth(30 - sd, 0, 30) * inside
    h += grain * 0.75 * inside - pits * 1.6 * inside
    # a few hairline cracks
    crack = cracks(S, 31, 13, inside, label)
    h -= crack * 3.4
    # now and then a small flower carved in a stone, as in the approved video
    carve = np.zeros((S, S))
    big = [i for i in range(1, n) if (label == i).sum() > 34000]
    for i in big[5::9]:         # rare: seen often, it gives away that the picture repeats
        m = label == i
        sx, sy = (np.roll(m, S // 2, 1), 0) if (m[:, 0].any() and m[:, -1].any()) else (m, 0)
        cy, cx = nd.center_of_mass(sx)
        if m[0].any() and m[-1].any():
            continue
        if sx is not m:
            cx = (cx - S // 2) % S
        dx = (xs - cx + S / 2) % S - S / 2
        dy = ys - cy
        a = np.arctan2(dy, dx) + P[..., 3] * 0
        rr = np.hypot(dx, dy)
        petal = 25 * (0.62 + 0.38 * np.abs(np.cos(a * 4)))
        carve = np.maximum(carve, smooth(3.2 - np.abs(rr - petal), 0, 2.6))
        carve = np.maximum(carve, smooth(6.5 - rr, 0, 3))
        carve = np.maximum(carve, smooth(2.6 - np.abs(rr - 35), 0, 2.2))
    h -= carve * 3.0
    nrm = relief(h, 0.62, 1.15, 10)
    # colour: near white, tinted in the game; each stone its own shade
    base = 0.70 + (P[..., 1] - 0.5) * 0.23 + lumps * 0.07 + grain * 0.035
    base = base + smooth(sd, 8, 40) * 0.05 - carve * 0.16 - crack * 0.2 - pits * 0.06
    base += smooth(14 - np.abs(sd - 11), 0, 14) * 0.05       # worn, paler edges
    hue = np.array([[1.0, .955, .985], [.95, .975, 1.0], [.965, 1.0, .985], [1.0, .975, .94], [.98, .955, 1.0]])
    col = base[..., None] * hue[(P[..., 2] * 4.99).astype(int)]
    mortar = np.array([0.36, 0.31, 0.42])      # dark plum, never black
    k = smooth(sd, -2.5, 3.5)[..., None]
    col = mortar * (1 + 0.25 * grain[..., None]) * (1 - k) + col * k
    save("stone", col)
    save("stone_n", nrm)


# ---------- the floors: worn slabs ----------

def slab():
    S = 1024
    r = np.random.default_rng(5)
    ys = np.arange(S)[:, None] * np.ones((1, S)) + noise((S, S), 1, 4, 41) * 7
    xs = np.ones((S, 1)) * np.arange(S)[None, :] + noise((S, S), 1, 4, 42) * 7
    y, x = ys % S, xs % S
    label = np.zeros((S, S), np.int32)
    # hand-set slabs on a 6 x 6 grid: (column, row, width, height), a seamless tiling
    grid = np.zeros((6, 6), int)
    n = 1
    shapes = [(2, 2), (3, 2), (2, 1), (2, 2), (1, 2), (2, 2), (3, 1), (1, 1), (2, 1), (1, 2)]
    for cy in range(6):
        for cx in range(6):
            if grid[cy, cx]:
                continue
            order = r.permutation(len(shapes))
            for q in order:
                w, h = shapes[q]
                cells = [((cy + a) % 6, (cx + b) % 6) for a in range(h) for b in range(w)]
                if all(grid[c] == 0 for c in cells):
                    for c in cells:
                        grid[c] = n
                    n += 1
                    break
            else:
                grid[cy, cx] = n
                n += 1
    label = grid[(y / S * 6).astype(int) % 6, (x / S * 6).astype(int) % 6]
    sd, pillow = blocks_height(label, 2.4, 15, 18)
    P = r.random((n + 1, 6))[label]
    lumps = noise((S, S), 2, 10, 43) * 0.6 + noise((S, S), 10, 50, 44, 1.2) * 0.4
    grain = noise((S, S), 60, 420, 45, 0.6)
    pits = smooth(noise((S, S), 40, 170, 46, 0.3), 0.45, 0.8)
    inside = smooth(sd, 0, 8)
    chips = np.clip(noise((S, S), 12, 60, 47, 0.8) - 0.3, 0, 1) * 2.4 * smooth(26 - sd, 0, 26)
    crack = cracks(S, 48, 12, inside, label)
    h = pillow * 7 + (lumps * 2.2 + P[..., 0] * 2.5) * inside - chips * 3.4 * inside + grain * 0.5 * inside - pits * 1.2 - crack * 2.6
    nrm = relief(h, 0.6, 1.2, 8)
    base = 0.76 + (P[..., 1] - 0.5) * 0.17 + lumps * 0.08 + grain * 0.03 - pits * 0.05 - crack * 0.18
    base += smooth(9 - np.abs(sd - 8), 0, 9) * 0.05
    hue = np.array([[1.0, .97, .985], [.965, .985, 1.0], [.98, 1.0, .985], [1.0, .985, .955]])
    col = base[..., None] * hue[(P[..., 2] * 3.99).astype(int)]
    k = smooth(sd, -2.0, 3.5)[..., None]
    col = np.array([0.40, 0.36, 0.45]) * (1 - k) + col * k
    save("slab", col)
    save("slab_n", nrm)


# ---------- the ceiling: big, quiet, rough-dressed stone ----------

def plaster():
    S = 512
    lumps = noise((S, S), 2, 9, 61) * 0.6 + noise((S, S), 9, 60, 62, 1.1) * 0.6
    grain = noise((S, S), 60, 250, 63, 0.5)
    ys, xs = np.mgrid[0:S, 0:S].astype(float)
    y = ys + noise((S, S), 1, 5, 64) * 4
    x = xs + noise((S, S), 1, 5, 65) * 4
    row = (y / S * 2).astype(int) % 2
    col_i = (((x + row * S * 0.25) % S) / S * 2).astype(int) % 2
    label = row * 2 + col_i + 1
    sd, pillow = blocks_height(label, 1.6, 8, 9)
    P = np.random.default_rng(3).random((6, 3))[label]
    h = pillow * 5 + lumps * 1.6 + grain * 0.35
    base = 0.80 + (P[..., 0] - 0.5) * 0.10 + lumps * 0.08 + grain * 0.03
    k = smooth(sd, -1, 3)
    save("plaster", (0.30 * (1 - k) + base * k)[..., None] * np.array([1, .985, 1.0]))
    save("plaster_n", relief(h, 0.55, 1.0, 6))


# ---------- wood: planks with rings, knots and nail heads ----------

def plank_field(W, H, seed, knots):
    """Grain of a board running along x: heights and shade."""
    r = np.random.default_rng(seed)
    ys, xs = np.mgrid[0:H, 0:W].astype(float)
    warp = noise((H, W), 1, 4, seed + 1) * 26 + noise((H, W), 3, 12, seed + 2) * 5
    v = ys + warp
    for _ in range(knots):
        kx, ky, s = r.uniform(0, W), r.uniform(0, H), r.uniform(9, 17)
        dx = (xs - kx + W / 2) % W - W / 2
        dy = (ys - ky + H / 2) % H - H / 2
        v += np.sign(dy) * s * 1.6 * np.exp(-(dx / (s * 2.6)) ** 2 - (dy / (s * 1.5)) ** 2)
    k = 2 * np.pi / H
    rings = 0.5 + 0.5 * np.sin(v * k * 13 + 1.7 * np.sin(v * k * 5) + 1.1 * np.sin(v * k * 3))
    fibre = np.random.default_rng(seed + 5).standard_normal((H, W))
    fibre = nd.gaussian_filter(fibre, (0.7, 26), mode="wrap")
    fibre /= np.abs(fibre).max()
    return rings, fibre


def wood():
    W, H = 1024, 512
    rings, fibre = plank_field(W, H, 71, 5)
    row = np.arange(H)[:, None] * np.ones((1, W))
    P = 4                         # four planks up the picture
    ph = H / P
    idx = (row / ph).astype(int)
    d = np.minimum(row % ph, ph - row % ph)
    shift = np.random.default_rng(9).integers(0, W, P)
    rr, ff = rings.copy(), fibre.copy()
    for i in range(P):
        m = idx == i
        rr[m] = np.roll(rings, shift[i], 1)[m]
        ff[m] = np.roll(fibre, shift[i], 1)[m]
    shade = np.array([0.03, -0.05, 0.06, -0.02])[idx]
    edge = np.sqrt(np.clip(1 - (1 - np.clip((d - 1.2) / 9, 0, 1)) ** 2, 0, 1))
    h = edge * 6 + rr * 1.5 + ff * 2.4
    base = 0.62 + rr * 0.22 + ff * 0.16 + shade
    k = smooth(d, 0.5, 4)
    col = tint(np.clip(base, 0, 1), (120, 78, 46), (255, 226, 188)) * (0.25 + 0.75 * k[..., None])
    save("wood", col)
    save("wood_n", relief(h, 0.6, 1.0, 6))


def crate():
    """One face of a crate: boards behind a frame with a cross brace and nails."""
    S = 512
    rings, fibre = plank_field(S, S, 81, 3)
    ys, xs = np.mgrid[0:S, 0:S].astype(float)
    # boards behind, upright
    bw = S / 5
    dist = np.minimum(xs % bw, bw - xs % bw)
    edge = np.sqrt(np.clip(1 - (1 - np.clip((dist - 1) / 7, 0, 1)) ** 2, 0, 1))
    shade = np.array([0.0, -0.06, 0.04, -0.03, 0.05])[(xs / bw).astype(int) % 5]
    h = edge * 4 + rings.T * 1.0 + fibre.T * 1.6
    base = 0.50 + rings.T * 0.16 + fibre.T * 0.12 + shade
    dark = smooth(dist, 0.5, 4)

    def lay(h, base, dark, sd, r_, f_, lift, sh):
        t = np.clip(sd / 9, 0, 1)
        e = np.sqrt(np.clip(1 - (1 - t) ** 2, 0, 1))
        on = sd > 0
        h = np.where(on, lift + e * 7 + r_ * 1.2 + f_ * 1.8, h)
        drop = smooth(16 + sd, 0, 16) * (~on)
        base = np.where(on, 0.62 + r_ * 0.18 + f_ * 0.12 + sh, base)
        dark = np.where(on, 0.55 + 0.45 * smooth(sd, 0, 5), dark * (1 - 0.5 * drop))
        return h, base, dark
    u = (xs + ys) / np.sqrt(2)
    v = (xs - ys) / np.sqrt(2)
    rd = nd.map_coordinates(rings, [(v % S), (u % S)], order=1, mode="wrap")
    fd = nd.map_coordinates(fibre, [(v % S), (u % S)], order=1, mode="wrap")
    h, base, dark = lay(h, base, dark, 34 - np.abs(v), rd, fd, 9, -0.02)
    fr = 66
    h, base, dark = lay(h, base, dark, np.minimum(fr - np.minimum(ys, S - 1 - ys), 400), rings, fibre, 16, 0.03)
    side = np.minimum(xs, S - 1 - xs)
    inner = np.minimum(ys, S - 1 - ys) - fr
    h, base, dark = lay(h, base, dark, np.minimum(fr - side, inner), rings.T, fibre.T, 16, 0.0)
    nail = np.zeros((S, S))
    for a in (22, 46):
        for b in (24, S - 25):
            for (cx, cy) in ((a, b), (S - 1 - a, b)):
                nail = np.maximum(nail, smooth(7 - np.hypot(xs - cx, ys - cy), 0, 3))
    h = h + nail * 5
    col = tint(np.clip(base, 0, 1), (150, 92, 44), (255, 214, 150)) * dark[..., None]
    col = col * (1 - 0.62 * nail[..., None]) + np.array([0.30, 0.27, 0.28]) * 0.62 * nail[..., None]
    save("crate", col)
    save("crate_n", relief(h, 0.55, 1.0, 7))


# ---------- round floors, one quarter each (the game mirrors it) ----------

def polar(S, reach):
    ys, xs = np.mgrid[0:S, 0:S].astype(float)
    xs, ys = (xs + 0.5) / S * reach, (ys + 0.5) / S * reach
    return np.hypot(xs, ys), np.arctan2(ys, xs), S / reach


def marble(S, seed, vein=1.0):
    """Soft cloudy marble with a few long, slanting veins that thicken and fade."""
    n = noise((S, S), 1, 30, seed, 1.25)
    ys, xs = np.mgrid[0:S, 0:S] / float(S)
    warp = noise((S, S), 1, 7, seed + 1, 1.3) * 0.24 + noise((S, S), 6, 60, seed + 2, 1.1) * 0.035
    v = np.zeros((S, S))
    for k, (ang, f) in enumerate(((0.7, 3), (0.95, 5))):
        u = (xs * np.cos(ang) + ys * np.sin(ang) + warp * (1 + 0.4 * k)) * f
        d = np.abs(u - np.round(u)) / f * S
        width = 1.0 + 3.2 * np.clip(noise((S, S), 1, 9, seed + 5 + k) + 0.2, 0, 1)
        fade = smooth(noise((S, S), 1, 6, seed + 9 + k), -0.05, 0.45)
        v = np.maximum(v, np.exp(-d / width) * fade * (1 - 0.35 * k))
    return 0.5 + 0.5 * n, v * vein


def hall():
    """The hall's floor: the approved carpet (red, cream, teal with gold leaves, cream,
    red, pale middle), woven, with gold cords, on a floor of cream stone slabs."""
    S, R = 2048, 5.0
    r, a, ppm = polar(S, R)
    m1, v1 = marble(S, 101)
    m2, v2 = marble(S, 111)
    fine = noise((S, S), 80, 700, 121, 0.5)
    # Thick wool: soft tufts with no even rows, for even rows ring when seen from far off
    # (moire, 2026-12-26). Tone on tone, a ring of petals lies in each red band.
    tuft = noise((S, S), 40, 260, 122)
    wool = tuft * 0.6 + noise((S, S), 3, 22, 123) * 0.8
    damask = np.zeros((S, S))
    for mid, long, n in ((2.075, 0.56, 16), (4.25, 0.19, 32)):
        q = (a * n / (2 * np.pi) + 0.5) % 1 - 0.5
        wide = 2 * np.pi * mid / n * 0.44
        t = np.clip(np.abs(r - mid) / long, 0, 1)
        gap = (wide * (1 - t ** 1.8) - np.abs(q) * 2 * np.pi * r / n) * ppm
        inside = smooth(gap, -1.5, 1.5) * (np.abs(r - mid) < long)
        damask = np.maximum(damask, inside * (1 - 0.65 * smooth(gap, 8, 11) + 0.5 * smooth(gap, 20, 24)))
    red, cream, teal, pale = [np.array(c) / 255 for c in ((172, 34, 36), (240, 224, 192), (28, 82, 92), (250, 236, 210))]
    rings = [(4.5, 99, cream), (4.0, 4.5, red), (3.7, 4.0, cream), (2.95, 3.7, teal), (2.75, 2.95, cream), (1.4, 2.75, red), (0, 1.4, pale)]
    col = np.zeros((S, S, 3))
    h = np.zeros((S, S))
    dark = np.ones((S, S))
    # stones per full turn in each ring (multiples of 8 mirror cleanly)
    cutn = {4.5: 0, 4.0: 0, 3.7: 0, 2.95: 0, 2.75: 0, 1.4: 0, 0: 0}     # a carpet has no joints
    for r0, r1, c in rings:
        m = (r >= r0) & (r < r1)
        mm, vv = (m1, v1) if c is not red and c is not teal else (m2, v2)
        shade = 0.86 + 0.2 * mm
        cc = c * shade[..., None]
        vein = np.array([0.72, 0.62, 0.55]) if (c is cream or c is pale) else c * 1.0 + 0.16
        if r0 < 4.5:      # wool: rows of stitches round the carpet, a little uneven, no veins
            cc = c * (0.88 + 0.10 * mm + 0.05 * wool)[..., None]
            if c is red:
                cc = cc * (1 - 0.20 * damask)[..., None]
        else:
            cc = cc * (1 - 0.5 * vv[..., None]) + vein * 0.5 * vv[..., None]
        k = cutn[r0]
        if k:
            step = 2 * np.pi / k
            off = 0.0 if r0 != 1.4 else step / 2
            q = (a + off) / step
            tone = np.random.default_rng(int(r0 * 100)).uniform(-0.055, 0.055, 200)
            cc = cc * (1 + tone[np.floor(q).astype(int) % 200])[..., None]
            seam = np.abs(q - np.round(q)) * step * r * ppm
            dark = np.where(m, np.minimum(dark, 0.55 + 0.45 * smooth(seam, 0.6, 2.6)), dark)
            h = np.where(m, h - 2.2 * (1 - smooth(seam, 0, 4)), h)
        if r0 == 4.5:         # square cream slabs in the corners
            x, y = r * np.cos(a), r * np.sin(a)
            for t in (x, y):
                q = t / 1.25
                seam = np.abs(q - np.round(q)) * 1.25 * ppm
                dark = np.where(m, np.minimum(dark, 0.6 + 0.4 * smooth(seam, 0.6, 2.6)), dark)
                h = np.where(m, h - 2.2 * (1 - smooth(seam, 0, 4)), h)
        col[m] = cc[m]
    gold = np.array([232, 178, 74]) / 255
    g = np.zeros((S, S))
    for e, w in ((4.5, .028), (4.0, .02), (3.7, .028), (2.95, .028), (2.75, .02), (1.4, .034)):
        g = np.maximum(g, smooth((w - np.abs(r - e)) * ppm, -0.8, 0.8))
    # sixteen gold leaves in the teal ring, each with a rib, and small dots between
    step = 2 * np.pi / 16
    for k in range(-1, 6):
        th = k * step
        px = r * np.cos(a - th) - 3.33
        py = r * np.sin(a - th)
        L, W = 0.18, 0.36
        # a leaf along the ring: pointed at both ends
        t = np.clip(np.abs(py) / W, 0, 1)
        d = (L * (1 - t ** 1.7) - np.abs(px)) * ppm
        leaf = smooth(d, -0.8, 0.8) * (np.abs(py) < W * 0.985)
        rib = smooth(2.0 - np.abs(px) * ppm, 0, 1.6) * (np.abs(py) < W * 0.82)
        g = np.maximum(g, leaf)
        h += leaf * np.clip(d, 0, 14) * 0.45 - rib * leaf * 3
        dark = dark * (1 - 0.35 * rib * leaf)
        th2 = th + step / 2
        rr = np.hypot(r * np.cos(a - th2) - 3.33, r * np.sin(a - th2)) * ppm
        g = np.maximum(g, smooth(0.055 * ppm - rr, -0.8, 0.8))
    # the pale middle: a flower of eight long petals drawn as thin gold lines
    q = (a / (np.pi / 4) + 0.5) % 1 - 0.5
    petal = 1.18 * np.cos(q * np.pi) ** 0.55
    line = smooth(1.9 - np.abs(r - petal) * ppm * 0.8, 0, 1.6) * (r < 1.25)
    q2 = (a / (np.pi / 4)) % 1 - 0.5
    petal2 = 0.72 * np.cos(q2 * np.pi) ** 0.55
    line = np.maximum(line, smooth(1.7 - np.abs(r - petal2) * ppm * 0.8, 0, 1.6) * (r < 0.8))
    line = np.maximum(line, smooth((0.16 - r) * ppm, -0.8, 0.8))
    blush = smooth(petal - r, 0, 0.9)[..., None] * 0.10 * (r < 1.4)[..., None]
    col = col * (1 - blush) + np.array([0.98, 0.72, 0.66]) * blush
    g = np.maximum(g, line)
    gm = (0.86 + 0.16 * fine + 0.1 * m1)[..., None] * gold
    col = col * (1 - g[..., None]) + gm * g[..., None]
    col *= dark[..., None] * (1 + fine * 0.035)[..., None]
    on = smooth((4.53 - r) * ppm, 0, 10)          # the carpet lies on the stone, with a soft shadow round it
    h += g * 1.4 * (r > 4.4) + fine * 0.25 + tuft * 1.1 * on - damask * 1.2 * on + on * 7
    col *= (1 - 0.38 * np.exp(-np.maximum(r - 4.53, 0) / 0.05) * (r > 4.53))[..., None]
    save("hall", col)
    n = relief(np.pad(h, 8, mode="reflect"), 0.5, 1.0, 6)[8:-8, 8:-8]
    n[..., 2] = np.minimum(n[..., 2], 1.0)
    save("hall_n", np.asarray(Image.fromarray((np.clip(n, 0, 1) * 255).astype(np.uint8)).resize((1024, 1024), Image.LANCZOS)) / 255.0)


def paving():
    """The round rooms' floor: rings of cut stone round a small flower."""
    S, R = 1024, 3.7
    r, a, ppm = polar(S, R)
    m1, v1 = marble(S, 131, 0.8)
    fine = noise((S, S), 60, 400, 133, 0.5)
    radii = [0, 0.55, 1.15, 1.8, 2.45, 3.05, 3.7, 9]
    count = [8, 8, 16, 24, 24, 32, 32]
    tone = np.random.default_rng(8).uniform(-0.1, 0.1, 400)
    base = np.zeros((S, S)); dark = np.ones((S, S)); h = np.zeros((S, S))
    for i in range(7):
        m = (r >= radii[i]) & (r < radii[i + 1])
        step = 2 * np.pi / count[i]
        q = a / step + (0.5 if i % 2 else 0)
        base = np.where(m, 0.83 + tone[(np.floor(q).astype(int) + i * 37) % 400] + (m1 - 0.5) * 0.12, base)
        d = np.minimum(np.abs(q - np.round(q)) * step * r, np.minimum(np.abs(r - radii[i]) + (9 if i == 0 else 0), np.abs(r - radii[i + 1]))) * ppm
        dark = np.where(m, 0.58 + 0.42 * smooth(d, 0.8, 7), dark)
        t = np.clip((d - 0.8) / 9, 0, 1)
        h = np.where(m, np.sqrt(np.clip(1 - (1 - t) ** 2, 0, 1)) * 4.5, h)
    base = base - v1 * 0.09 + fine * 0.03
    q = (a / (np.pi / 4) + 0.5) % 1 - 0.5
    petal = 0.5 * np.cos(q * np.pi) ** 0.5
    fl = smooth((petal - r) * ppm, -1, 1)
    col = (base * dark)[..., None] * np.ones(3)
    gold = np.array([1.0, 0.80, 0.42])
    col = col * (1 - 0.75 * fl[..., None]) + gold * (0.8 + 0.15 * m1[..., None]) * 0.75 * fl[..., None]
    save("paving", col)
    save("paving_n", relief(np.pad(h + fine * 0.4 + fl * 2, 8, mode="reflect"), 0.55, 1.0, 5)[8:-8, 8:-8])


def rug():
    """A round woven rug: deep red with the approved gold ring, a leaf border and a fringe
    of threads; every thread is a tiny ridge."""
    S, R = 1024, 2.4
    r, a, ppm = polar(S, R)
    red, deep, gold, cream, navy = [np.array(c) / 255 for c in ((178, 34, 46), (126, 18, 36), (236, 184, 84), (250, 226, 178), (44, 40, 92))]
    soft = noise((S, S), 2, 30, 141)
    ring_n = r * ppm / 5.5
    turn = a * (180 / np.pi) * 2.0
    weave = 0.5 + 0.5 * np.sin(2 * np.pi * (ring_n + 0.5 * (np.floor(turn) % 2)))
    thread = 0.5 + 0.5 * np.cos(2 * np.pi * turn)
    col = np.ones((S, S, 3)) * red
    def put(mask, c):
        k = np.clip(mask, 0, 1)[..., None]
        col[:] = col * (1 - k) + np.array(c) * k
    ss = lambda d: smooth(d * ppm, -1.2, 1.2)
    put(ss(1.85 - r) * 1.0, red)
    put(ss(0.17 / 2 - np.abs(r - 1.935)), gold)                 # the approved gold ring
    put(ss(0.012 - np.abs(r - 1.80)), gold)
    put(ss(0.10 - np.abs(r - 2.14)), deep)
    for k in range(-1, 13):                                      # small gold leaves round the edge
        th = k * 2 * np.pi / 40
        px, py = r * np.cos(a - th) - 2.14, r * np.sin(a - th)
        put(ss(0.045 * (1 - np.clip(np.abs(py) / 0.10, 0, 1) ** 1.6) - np.abs(px)) * (np.abs(py) < 0.095), gold)
    q = (a / (np.pi / 4) + 0.5) % 1 - 0.5
    for size, c in ((1.42, deep), (1.36, gold), (1.33, red), (0.98, deep), (0.80, gold), (0.77, navy), (0.44, gold), (0.40, cream)):
        qq = q if size in (1.42, 1.36, 1.33, 0.80, 0.77) else (a / (np.pi / 4)) % 1 - 0.5
        put(ss(size * (0.62 + 0.38 * np.cos(qq * np.pi) ** 0.8) - r), c)
    put(ss(0.16 - r), gold)
    col *= (0.87 + 0.06 * weave + 0.03 * thread + 0.09 * soft)[..., None]
    h = weave * 1.4 + thread * 0.7 + soft * 1.5
    save("rug", col)
    save("rug_n", relief(np.pad(h, 8, mode="reflect"), 0.5, 0.8, 4)[8:-8, 8:-8])


# ---------- clouds and sky ----------

def grain():
    """The fine grain on the flat pages' tablets and paper: light and dark flecks and a
    few long fibres, see-through everywhere else (art/slab.gd lays it over any colour)."""
    S = 384
    long = nd.gaussian_filter1d(noise((S, S), 20, 190, 402, 0.1), 7, axis=1, mode="wrap")
    long = long / np.abs(long).max()
    n = 0.55 * long + 0.45 * noise((S, S), 2, 12, 403, 1.0) + 0.30 * noise((S, S), 40, 190, 404, 0.0)
    n = np.clip(n / (np.abs(n).max() * 0.8), -1, 1)
    a = (np.abs(n) ** 1.2 * 0.20 * 255 / 4).round() * 4
    rgba = np.dstack([np.where(n > 0, 255, 0)] * 3 + [np.clip(a, 0, 255)]).astype(np.uint8)
    Image.fromarray(rgba, "RGBA").save(os.path.join(OUT, "grain.png"), optimize=True)


def clouds():
    """Heights of a sea of clouds, seamless: billows on billows, like cauliflower."""
    S = 512
    ys, xs = np.mgrid[0:S, 0:S] / float(S)
    wx = noise((S, S), 2, 9, 158) * 0.035
    wy = noise((S, S), 2, 9, 159) * 0.035
    q = np.dstack([(xs + wx) % 1, (ys + wy) % 1]).reshape(-1, 2)
    out = np.zeros((S, S))
    for i, (cells, w) in enumerate(((14, 1.0), (60, 0.62), (240, 0.33), (900, 0.15))):
        r = np.random.default_rng(151 + i)
        pts = r.random((cells, 2))
        size = r.uniform(0.75, 1.0, cells)
        tiled = np.concatenate([pts + [a, b] for a in (-1, 0, 1) for b in (-1, 0, 1)])
        dist, near = cKDTree(tiled).query(q, k=3)
        reach = 1.02 / np.sqrt(cells)
        puff = np.clip(1 - (dist / reach) ** 2, 0, 1) * size[near % cells]
        puff = np.sqrt((puff ** 3).sum(1) ** (2 / 3.0)).reshape(S, S)        # round heads that melt together
        out += w * puff * (1 if i == 0 else 0.35 + 0.65 * np.clip(out, 0, 1))
    out = blur(out, 0.9)
    out = np.clip((out - out.min()) / (out.max() - out.min()), 0, 1)
    gx = (np.roll(out, -1, 1) - np.roll(out, 1, 1)) * 34
    gy = (np.roll(out, -1, 0) - np.roll(out, 1, 0)) * 34
    inv = 1 / np.sqrt(gx ** 2 + gy ** 2 + 1)
    save("clouds", np.dstack([-gx * inv * .5 + .5, -gy * inv * .5 + .5, out]))


def mist():
    """Folded, drifting mist seen from far above, seamless: smooth noise bent by smoother
    noise, so it curls like real fog. R: the mist's body, G: finer wisps, B: its light side."""
    S = 1024
    ys, xs = np.mgrid[0:S, 0:S].astype(float)
    def bent(seed, lo, hi, power, bend):
        f = noise((S, S), lo, hi, seed, power)
        u, v = noise((S, S), 1, 4, seed + 1) * bend, noise((S, S), 1, 4, seed + 2) * bend
        u2, v2 = noise((S, S), 3, 11, seed + 3) * bend * 0.3, noise((S, S), 3, 11, seed + 4) * bend * 0.3
        return nd.map_coordinates(f, [(ys + v + v2) % S, (xs + u + u2) % S], order=1, mode="wrap")
    def even(a):
        rank = np.argsort(np.argsort(a.ravel())).reshape(a.shape) / a.size
        return 0.5 * rank + 0.5 * np.clip((a - a.min()) / (a.max() - a.min()), 0, 1)
    body = even(blur(bent(501, 1, 12, 1.7, 120), 3))
    wisp = even(blur(bent(521, 5, 60, 1.5, 70), 1.2))
    side = body * 0.75 + wisp * 0.25
    g = (np.roll(blur(side, 7), 16, 1) - np.roll(blur(side, 7), -16, 1) + np.roll(blur(side, 7), 16, 0) - np.roll(blur(side, 7), -16, 0))
    save("mist", np.dstack([body, wisp, np.clip(0.5 + g * 1.5, 0, 1)]))


def sky():
    """The night all round: a violet glow at the horizon, layers of far mountains
    standing in mist, and a band of faint star cloud. 0 at the bottom is 8 degrees below
    the horizon, the top is straight up."""
    W, H = 2048, 1024
    el = np.linspace(90, -8, H)[:, None] * np.ones((1, W))
    az = np.linspace(0, 2 * np.pi, W, endpoint=False)[None, :] * np.ones((H, 1))
    def ramp(x, stops):
        xs_ = [s[0] for s in stops]
        return np.dstack([np.interp(x, xs_, [s[1][i] / 255 for s in stops]) for i in range(3)])
    col = ramp(el, [(-8, (108, 98, 178)), (0, (116, 104, 186)), (4, (98, 86, 172)), (12, (66, 58, 140)), (28, (38, 36, 100)), (55, (22, 22, 70)), (90, (14, 15, 52))])
    # warm-pink glow toward one side, where the moon stands
    glow = np.exp(-((az - 3.9) / 0.95) ** 2) * np.exp(-np.maximum(el, 0) / 13)
    col += glow[..., None] * np.array([0.25, 0.14, 0.20])
    # the star cloud: a slanted band
    d = np.sin(np.radians(el)) * 0.62 - np.cos(np.radians(el)) * np.sin(az - 0.6) * 0.78
    n = noise((H, W), 2, 60, 161, 1.1)
    band = np.exp(-(d / 0.20) ** 2) * (0.55 + 0.6 * n) * smooth(el, 8, 35)
    col += np.clip(band, 0, 1)[..., None] * np.array([0.10, 0.09, 0.17])
    # mountains, far to near
    for i, (h0, rough, c, haze) in enumerate(((5.2, 3.4, (92, 84, 164), 0.62), (3.3, 2.7, (70, 64, 142), 0.66), (1.7, 2.0, (52, 49, 118), 0.72))):
        r = np.random.default_rng(170 + i)
        line = np.zeros(W)
        for k in range(1, 90):
            line += np.sin(np.arange(W) / W * 2 * np.pi * k * (2 if k < 5 else 1) + r.uniform(0, 7)) * r.normal() / (k ** 1.08)
        line = np.abs(line) if i == 0 else line
        line = h0 + rough * line / np.abs(line).max()
        m = smooth(line[None, :] - el, -0.07, 0.07)
        depth = np.clip((line[None, :] - el) / (h0 + rough * 0.6), 0, 1)
        mc = np.array(c) / 255
        ridge = noise((H, W), 20, 160, 180 + i, 1.0)
        body = mc * (1 + 0.10 * ridge[..., None]) * (1 - depth[..., None] * haze) + np.array((112, 102, 184)) / 255 * depth[..., None] * haze
        body += glow[..., None] * np.array([0.13, 0.08, 0.12])
        col = col * (1 - m[..., None]) + body * m[..., None]
    col += (np.random.default_rng(1).random((H, W, 1)) - 0.5) / 160      # no banding
    save("sky", col)


# ---------- small pictures ----------

def paper():
    """A lantern's ribbed paper lit from inside: brightest round its middle."""
    H, W = 256, 256
    v = np.linspace(0, 1, H)[:, None] * np.ones((1, W))
    rib = np.abs(np.sin(v * 7 * np.pi)) ** 0.5
    glow = 0.30 + 0.70 * np.exp(-((v - 0.52) / 0.27) ** 2)
    fib = noise((H, W), 8, 90, 201, 0.9)
    a = glow * (0.74 + 0.26 * rib) * (1 + 0.10 * fib)
    hot = np.clip(a, 0, 1)[..., None]
    save("paper", hot * np.array([1.0, 0.96, 0.90]) ** (2.2 * (1 - hot)))


def mushroom():
    """A mushroom's cap from its top (upper edge) to its underside: pale dots of uneven
    size, then the gills. See-through spots are not tinted by the cap's colour."""
    H, W = 256, 512
    ys, xs = np.mgrid[0:H, 0:W].astype(float)
    v = ys / H
    r = np.random.default_rng(22)
    dots = np.zeros((H, W))
    rows = [(0.0, 1, 0.075), (0.20, 5, 0.050), (0.36, 8, 0.045), (0.50, 11, 0.030)]
    for vv, n, size in rows:
        for k in range(n):
            u = (k + r.uniform(-0.22, 0.22) + 0.5) / n
            s = size * r.uniform(0.7, 1.15)
            cy = vv + r.uniform(-0.03, 0.03) * (n > 1)
            lat = max(np.sin(min(1.0, vv / 0.62) * np.pi / 2), 0.02)
            dx = ((xs / W - u + 0.5) % 1 - 0.5) * lat * 2 * np.pi * 0.36
            d = np.hypot(dx if n > 1 else 0 * dx, v - cy)
            dots = np.maximum(dots, smooth(s - d, -0.004, 0.006))
    gill = v > 0.665
    base = 0.90 + 0.05 * noise((H, W), 4, 40, 23) - 0.22 * smooth(v, 0.42, 0.66)
    lines = 0.62 + 0.30 * np.abs(np.sin(xs / W * np.pi * 34)) ** 0.6
    col = np.where(gill, lines, base)[..., None] * np.ones(3)
    col = np.where(gill[..., None], col * np.array([1.0, 0.92, 0.84]), col)
    col = col * (1 - dots[..., None]) + np.array([1.0, 0.985, 0.95]) * dots[..., None]
    alpha = np.where(gill, 0.45, 1.0) * (1 - dots)
    img = np.dstack([col, alpha])
    Image.fromarray((np.clip(img, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA").save(os.path.join(OUT, "mushroom.png"))
    print("wrote mushroom")


def parchment():
    H, W = 512, 768
    n = noise((H, W), 1, 14, 211) * 0.5 + noise((H, W), 14, 120, 212, 0.9) * 0.35
    ys, xs = np.mgrid[0:H, 0:W].astype(float)
    e = np.minimum(np.minimum(xs, W - xs), np.minimum(ys, H - ys)) + noise((H, W), 2, 30, 213) * 16
    k = smooth(e, -4, 90)
    col = (0.90 + 0.09 * n)[..., None] * (np.array([0.72, 0.50, 0.30]) * (1 - k[..., None]) + np.ones(3) * k[..., None])
    line = smooth(1.8 - np.abs(np.minimum(np.minimum(xs, W - xs), np.minimum(ys, H - ys)) - 30), 0, 1.4)
    col = col * (1 - 0.45 * line[..., None])
    save("parchment", col)


def carved():
    """Smooth cut stone for pillars, posts and mouldings: soft clouding, faint veins and
    tool marks, no joints."""
    S = 512
    cloud = noise((S, S), 1, 7, 301) * 0.6 + noise((S, S), 7, 40, 302) * 0.4
    grain = noise((S, S), 60, 250, 303, 0.4)
    ridge = 1 - np.abs(noise((S, S), 2, 10, 304)) * 5
    vein = np.clip(ridge, 0, 1) ** 3 * np.clip(noise((S, S), 1, 5, 305) + 0.35, 0, 1)
    pits = np.clip(noise((S, S), 30, 110, 306) - 0.55, 0, 1) * 2
    base = 0.84 + cloud * 0.10 + grain * 0.022 - vein * 0.09 - pits * 0.10
    save("carved", base[..., None] * (np.array([1, .985, .99]) + cloud[..., None] * np.array([.015, 0, -.02])))
    save("carved_n", relief(cloud * 2.2 + grain * 0.30 - pits * 1.6 - vein * 0.5, 0.5, 0.9, 6))


def sweet():
    """The skin of a laddu: little round drops pressed together, with a sugar shine."""
    S = 256
    ys, xs = (np.mgrid[0:S, 0:S] + 0.5) / S
    rr = np.random.default_rng(711)
    g = (np.stack(np.meshgrid(np.arange(9), np.arange(9)), -1).reshape(-1, 2) + rr.uniform(0.15, 0.85, (81, 2))) / 9
    tiled = np.concatenate([g + [i, j] for i in (-1, 0, 1) for j in (-1, 0, 1)])
    d, k = cKDTree(tiled).query(np.dstack([xs, ys]).reshape(-1, 2), k=2)
    gap = ((d[:, 1] - d[:, 0]) * S).reshape(S, S)
    tone = rr.uniform(-0.09, 0.07, 81)[k[:, 0] % 81].reshape(S, S)
    dome = np.sqrt(np.clip(1 - (1 - np.clip(gap / 15, 0, 1)) ** 2, 0, 1))
    save("sweet", np.repeat((0.74 + 0.22 * dome + tone)[..., None], 3, 2))
    save("sweet_n", relief(dome * 9, 0.55, 0.9, 5))


def tile():
    """One pale floor tile of a puzzle square: worn edges, a thin cut line and a small
    flower in the middle, hardly there, so what stands on it stays easy to see."""
    S = 512
    ys, xs = (np.mgrid[0:S, 0:S] + 0.5) / S - 0.5
    edge = 0.5 - np.maximum(np.abs(xs), np.abs(ys))
    cloud = noise((S, S), 1, 6, 611)
    grain = noise((S, S), 40, 200, 612, 0.5)
    q = np.maximum(np.maximum(np.abs(xs), np.abs(ys)) - 0.36, 0)
    corner = np.sqrt(np.maximum(np.abs(xs) - 0.36, 0) ** 2 + np.maximum(np.abs(ys) - 0.36, 0) ** 2)
    line = np.exp(-((corner - 0.045) / 0.0045) ** 2) * (q > 0)
    r, a = np.hypot(xs, ys), np.arctan2(ys, xs)
    petal = 0.050 + 0.052 * np.abs(np.cos(a * 4)) ** 0.7
    flower = np.exp(-((r - petal) / 0.0045) ** 2) + np.exp(-((r - 0.030) / 0.0045) ** 2)
    cut = np.clip(line + flower * 0.8, 0, 1)
    wear = 1 - smooth(edge + cloud * 0.006, 0.0, 0.045)
    base = 0.95 + cloud * 0.045 + grain * 0.012 - cut * 0.15 - wear * 0.07
    save("tile", base[..., None] * (np.array([1, .985, .96]) + cloud[..., None] * np.array([.012, 0, -.02])))
    save("tile_n", relief(cloud * 1.2 + grain * 0.22 - blur(cut, 1.2) * 3.2 - wear * 1.8, 0.5, 0.5, 6))


def block():
    """One face of a puzzle block: a chamfered frame round a sunk panel with an open
    flower of eight petals standing out of it, cut from the same stone as the pillars."""
    S = 512
    ys, xs = (np.mgrid[0:S, 0:S] + 0.5) / S - 0.5
    cloud = noise((S, S), 1, 7, 341) * 0.6 + noise((S, S), 7, 40, 342) * 0.4
    grain = noise((S, S), 60, 250, 343, 0.4)
    pits = np.clip(noise((S, S), 30, 110, 344) - 0.55, 0, 1) * 2
    def inset(at, round_by):
        """How far inside a round-cornered square of half width `at`."""
        k = at - round_by
        q = np.hypot(np.maximum(np.abs(xs) - k, 0), np.maximum(np.abs(ys) - k, 0))
        return round_by - np.where((np.abs(xs) < k) | (np.abs(ys) < k), np.maximum(np.maximum(np.abs(xs), np.abs(ys)) - k, 0), q)
    e = inset(0.355, 0.07) + cloud * 0.002
    h = 14 * (1 - smooth(e, -0.012, 0.020)) + 5 * np.exp(-((e - 0.040) / 0.009) ** 2)
    r, a = np.hypot(xs, ys), np.arctan2(ys, xs)
    seen = np.zeros((S, S))
    for turn, out, lift in ((0.5, 0.272, 5.0), (0.0, 0.250, 9.0)):
        q = ((a / (np.pi / 4)) + turn) % 1 - 0.5
        f = np.clip((r - 0.05) / (out - 0.05), 0, 1)
        half = 0.47 * np.sin(np.clip(f * 0.86 + 0.14, 0, 1) * np.pi) ** 0.6 * (np.pi / 4) * r
        d = half - np.abs(q) * (np.pi / 4) * r
        d = np.where((r > out) | (r < 0.05), -0.01, d)
        m = smooth(d, 0.0, 0.007)
        cup = lift + 6.5 * np.sqrt(np.clip(d / 0.045, 0, 1)) - 4.0 * np.exp(-(q * (np.pi / 4) * r / 0.006) ** 2) * f
        h = h * (1 - m) + cup * m
        seen = np.maximum(seen * (1 - m * 0.4), m)
    boss = np.sqrt(np.clip(1 - (r / 0.062) ** 2, 0, 1))
    h = np.where(r < 0.062, 11 + 9 * boss, h)
    wear = np.clip(h - blur(h, 6), 0, 5) / 5
    n = blur(h, 1.1) + cloud * 2.0 + grain * 0.35 - pits * 1.6
    base = 0.80 + cloud * 0.08 + grain * 0.02 - pits * 0.08 + wear * 0.13 + 0.05 * seen - 0.16 * smooth(e, 0.0, 0.03) * (1 - seen) * (r > 0.062)
    save("block", base[..., None] * (np.array([1, .985, .99]) + cloud[..., None] * np.array([.015, 0, -.02])))
    save("block_n", relief(n, 0.55, 1.0, 9))


def lotus():
    """One quarter of a carved round ceiling, 4.3 m across: rings of overlapping petals
    round an open flower, with beaded bands between them."""
    S, R = 1024, 4.3
    r, a, ppm = polar(S, R)
    h = np.zeros((S, S))
    shade = np.ones((S, S)) * 0.86
    ss = lambda d, w=1.5: smooth(d * ppm, -w, w)
    def petals(inner, outer, count, lift, turn):
        """Petals as pointed bowls: hollow in the middle, a raised rim, a rib."""
        nonlocal h, shade
        for half in (0.5, 0.0):                      # the back row first
            step = 2 * np.pi / count
            q = (a / step + half + turn) % 1 - 0.5
            back = half == 0.5
            top = outer if back else inner + (outer - inner) * 0.86
            f = np.clip((r - inner) / (top - inner), 0, 1)
            wide = 0.5 * np.sin(np.clip(f * 0.80 + 0.20, 0, 1) * np.pi) ** 0.62 * (1 if back else 0.98)
            inside = (wide - np.abs(q)) * step * r
            inside = np.where((r < inner) | (r > top), -1, inside)
            m = ss(inside)
            bowl = np.clip(inside / 0.10, 0, 1)
            shape = lift * (0.45 + 0.55 * f) + 5.0 * np.exp(-(inside / 0.030) ** 2) - 3.0 * bowl * (1 - f * 0.4)
            shape += 2.2 * np.exp(-(q * step * r / 0.022) ** 2) * bowl
            base = shape + (0 if back else 5)
            h = h * (1 - m) + base * m
            shade = shade * (1 - m) + (0.80 + 0.13 * f + (0.0 if back else 0.05)) * m
            edge = np.exp(-(np.clip(-inside, 0, 9) / 0.035) ** 2) * (1 - m)
            shade *= 1 - 0.38 * edge * (r > inner) * (r < outer + 0.05)
    def band(at, wide, count):
        nonlocal h, shade
        d = np.abs(r - at)
        m = ss(wide - d)
        h = h * (1 - m) + 7 * m
        q = ((a / (2 * np.pi / count)) % 1 - 0.5) * (2 * np.pi / count) * at
        bead = np.clip(1 - np.hypot(q, r - at) / (wide * 0.72), 0, 1)
        h = h + np.sqrt(bead) * 9 * m
        shade = shade * (1 - m) + (0.68 + 0.27 * np.sqrt(bead)) * m
    petals(2.95, 4.12, 32, 6, 0.0)
    band(2.86, 0.085, 128)
    petals(1.72, 2.74, 24, 6, 0.25)
    band(1.62, 0.075, 80)
    petals(0.62, 1.50, 16, 6, 0.0)
    band(0.54, 0.06, 32)
    m = ss(0.46 - r)
    h = h * (1 - m) + 8 * m
    grain = noise((S, S), 4, 60, 311) * 0.6 + noise((S, S), 60, 300, 312, 0.5) * 0.3
    h = blur(h, 1.1) + grain * 1.2
    save("lotus", (shade * (1 + grain * 0.06))[..., None] * np.array([1, .985, .985]))
    n = relief(np.pad(h, 16, mode="reflect"), 0.42, 0.9, 7)[16:-16, 16:-16]
    save("lotus_n", n)


def sand():
    """Wind-rippled sand."""
    S = 512
    ys, xs = np.mgrid[0:S, 0:S].astype(float)
    warp = noise((S, S), 1, 5, 401) * 38 + noise((S, S), 5, 16, 402) * 9
    ph = (ys * 9 / S + xs * 2 / S) * 2 * np.pi + warp * 0.075
    rip = 0.5 + 0.5 * np.sin(ph + 0.45 * np.sin(ph))
    grain = noise((S, S), 80, 256, 403, 0.2)
    dune = noise((S, S), 1, 5, 404)
    h = rip * 5.5 + dune * 5 + grain * 0.9
    save("sand", (0.80 + 0.13 * rip + 0.05 * dune + 0.05 * grain)[..., None] * np.array([1, .985, .95]))
    save("sand_n", relief(h, 0.75, 0.7, 6))


ALL = dict(block=block, grain=grain, sweet=sweet, tile=tile, mist=mist, sand=sand, carved=carved, lotus=lotus, paper=paper, mushroom=mushroom, parchment=parchment, stone=stone, slab=slab, plaster=plaster, wood=wood, crate=crate, hall=hall, paving=paving, rug=rug, clouds=clouds, sky=sky)

if __name__ == "__main__":
    for name in (sys.argv[1:] or ALL):
        ALL[name]()
