"""Work out the dungeon's light beforehand and keep it as two pictures.

Why: the dungeon has about eighty lanterns. The browser can light one surface by only
eight lamps at a time, so before, the lanterns gave no light at all and the walls were
lit by a few strong lamps with no shadows. Here the light of every lantern is worked out
once, with soft shadows behind walls and pillars, light that spills through doorways,
light thrown back by floors and walls, dark corners and moonlight outside. The game
only looks it up (game/art/paint.gd), which costs a slow computer almost nothing.

usage:
  godot --headless --path game --script dev/dump_light.gd -- OUT.json
  python tools/art_gen/bake_light.py OUT.json
writes: game/assets/textures/light.png and light_way.png. Both hold four layers of the
68 x 68 m round the hall (at 0, 0.7, 2.2 and 4.1 m), two by two. light: the square root
of a quarter of the light. light_way: the way the light mostly comes from.
"""
import json
import os
import sys
from concurrent.futures import ThreadPoolExecutor

import numpy as np
from PIL import Image
from scipy import ndimage as nd

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "game", "assets", "textures")
N, SPAN = 768, 68.0
LAYERS = [0.02, 0.7, 2.2, 4.0]
PX = N / SPAN
D = json.load(open(sys.argv[1]))
WH = D["wall_height"]
c = (np.arange(N) + 0.5) / PX - SPAN / 2
X, Z = np.meshgrid(c, c)


def at(v):
    return (v + SPAN / 2) * PX


# --- the plan: walls, floors, open air
wall = np.zeros((N, N), bool)
for x, z, faces_x in D["walls"]:
    hx, hz = (0.17, 0.27) if faces_x else (0.27, 0.17)
    wall |= False
    wall[int(at(z - hz)):int(at(z + hz)) + 1, int(at(x - hx)):int(at(x + hx)) + 1] = True
room = np.zeros((N, N), bool)
floor = np.zeros((N, N, 3)) + np.array([0.10, 0.10, 0.22])


def lin(h):
    v = np.array([int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)])
    return v ** 2.2


for r in D["rects"]:
    m = (X > r["x0"]) & (X < r["x1"]) & (Z > r["z0"]) & (Z < r["z1"])
    if r["kind"] != "landing":
        room |= m
    floor[m] = np.array([0.75, 0.45, 0.30]) if r["kind"] == "hall" else lin(D["tints"].get(r["arm"], "#9c94d8")) * 0.8 + 0.06
round_room = np.zeros((N, N), bool)
round_gap = np.full((N, N), 99.0)        # how far inside a round room's edge
for x, z, r, arm in D["dots"]:
    q = r + 0.3 - np.hypot(X - x, Z - z)
    round_room |= q > 0
    round_gap = np.where(q > 0, q, round_gap)
    floor[q > 0.2] = lin(D["tints"][arm]) * 0.5 + 0.35
solid = wall.astype(np.float32)
# pillars throw shadows too
stand = np.zeros((N, N), np.float32)
for x, z, r in D["things"]:
    if 0.33 < r < 0.35:
        stand[np.hypot(X - x, Z - z) < 0.13] = 1

light = np.zeros((4, N, N, 3))
way = np.zeros((4, N, N, 3))


def seen(cx, cz, x0, x1, z0, z1, block):
    """How much of a point light at (cx, cz) each spot of a window sees."""
    yy, xx = np.mgrid[z0:z1, x0:x1].astype(np.float32)
    v = np.ones(xx.shape, np.float32)
    steps = 48
    for i in range(1, steps):
        f = i / steps
        v *= 1 - nd.map_coordinates(block, [cz + (yy - cz) * f, cx + (xx - cx) * f], order=1, mode="constant")
        if i % 12 == 0 and v.max() < 0.02:
            break
    return v


block = np.maximum(solid, stand)


def shadowed(lamp):
    """What one lantern lights: its window and how much of the lantern each spot sees."""
    lx, ly, lz, r, g, b, power, reach = lamp
    x0, x1 = max(0, int(at(lx - reach))), min(N, int(at(lx + reach)) + 1)
    z0, z1 = max(0, int(at(lz - reach))), min(N, int(at(lz + reach)) + 1)
    v = 0
    for ox, oz in ((0, 0), (.13, .05), (-.12, .08), (.03, -.14)):       # a round lantern: soft shadows
        v = v + seen(at(lx + ox) - .5, at(lz + oz) - .5, x0, x1, z0, z1, block) / 4
    return x0, x1, z0, z1, v


with ThreadPoolExecutor(8) as pool:
    windows = list(pool.map(shadowed, D["lanterns"]))
for lamp, (x0, x1, z0, z1, v) in zip(D["lanterns"], windows):
    lx, ly, lz, r, g, b, power, reach = lamp
    dx, dz = lx - X[z0:z1, x0:x1], lz - Z[z0:z1, x0:x1]
    for k, y in enumerate(LAYERS):
        dy = ly - y
        d2 = dx * dx + dy * dy + dz * dz
        d = np.sqrt(d2)
        fall = np.clip(1 - (d / reach) ** 4, 0, 1) ** 2 / (0.55 + d2 * 0.42)
        e = power * fall * v
        # Paper keeps its hue, but the light it throws is nearer to warm white.
        hue = np.array([r, g, b]) * 0.40 + np.array([1.0, 0.74, 0.48]) * 0.60
        light[k, z0:z1, x0:x1] += e[..., None] * hue
        way[k, z0:z1, x0:x1] += (e / d)[..., None] * np.dstack([dx, np.full_like(dx, dy), dz])

# --- light thrown back: it spreads inside the rooms and takes the floor's colour
lum0 = light[0].copy()
free = (~wall).astype(float)
bounce = lum0 * (0.35 * floor + 0.18)
spread = bounce.copy()
total = np.zeros_like(bounce)
for sigma in (4, 9, 16):
    w = nd.gaussian_filter(free, sigma) + 1e-3
    spread = np.dstack([nd.gaussian_filter(spread[..., i] * free, sigma) / w for i in range(3)]) * free[..., None]
    total += spread * 0.75
# --- a soft violet light everywhere inside, moonlight outside
moon = np.array(D["moon"]); moon = moon / np.linalg.norm(moon)
outside = ~(room | wall)
air = nd.gaussian_filter((outside & ~round_room).astype(float), 5)
edge = np.exp(-np.clip(round_gap, 0, 9) / 1.6) * round_room
sky = np.clip(np.where(outside & ~round_room, 1.0, 0) + edge * 0.65 + air * 0.5 * round_room, 0, 1)
inner = np.array([0.20, 0.16, 0.30])
night = np.array([0.40, 0.39, 0.60])
beam = np.array([0.38, 0.40, 0.58])
to_wall = nd.distance_transform_edt(~wall) / PX
for k, y in enumerate(LAYERS):
    amb = inner * np.where(outside, 0, 1)[..., None] + night * sky[..., None]
    # moonlight: slides in under the roofs of the round rooms, stopped by walls and pillars
    run = (WH - y) / moon[1]
    lit = np.where(outside | round_room, 1.0, 0.0)
    for i in range(1, 60):
        f = i / 60 * 14.0
        h = y + f * moon[1] / np.hypot(moon[0], moon[2])
        qx = at(X + moon[0] / np.hypot(moon[0], moon[2]) * f) - .5
        qz = at(Z + moon[2] / np.hypot(moon[0], moon[2]) * f) - .5
        if h < WH:
            lit *= 1 - nd.map_coordinates(np.maximum(block, room.astype(np.float32) * 0.0), [qz, qx], order=1)
        elif h < WH + 0.6:
            lit *= 1 - nd.map_coordinates((round_room | room).astype(np.float32), [qz, qx], order=1)
    lit = nd.gaussian_filter(lit, 1.0 + 0.4 * k)
    amount = [1.0, 0.9, 0.62, 0.8][k]
    # corners are darker, most of all where wall meets floor or ceiling
    ao = 1 - [0.42, 0.18, 0.08, 0.32][k] * np.exp(-np.clip(to_wall - 0.02, 0, 9) / [0.34, 0.4, 0.4, 0.4][k]) * ~outside
    if k == 0:
        for x, z, r in D["things"]:
            d = np.hypot(X - x, Z - z)
            ao *= 1 - 0.62 * np.clip(1 - (d - r * 0.55) / (r * 1.15), 0, 1) ** 1.6
    extra = total * amount + amb
    e = extra.mean(-1)
    way[k] += e[..., None] * np.array([0, 0.30, 0]) + (night.mean() * sky * 0.35)[..., None] * moon
    light[k] += extra
    m = lit[..., None] * beam
    light[k] += m
    way[k] += m.mean(-1)[..., None] * moon
    light[k] *= ao[..., None]

# --- which way the light mostly comes from, as a share of all of it
# Bright places are held back softly, so nothing near a lantern turns plain white.
mean = light.mean(-1) / 1.0
weight = np.zeros_like(way)
for k in range(4):
    way[k] /= np.maximum(np.linalg.norm(way[k], axis=-1, keepdims=True), light[k].mean(-1, keepdims=True) + 1e-4)
    # fill the walls' own space from the nearest room, so nothing dark leaks out of them
    near = nd.distance_transform_edt(wall, return_distances=False, return_indices=True)
    light[k] = light[k][near[0], near[1]]
    way[k] = way[k][near[0], near[1]]
    top = light[k].max(-1, keepdims=True)
    light[k] *= 1 / (1 + np.maximum(top - 0.45, 0) * 0.62)
    light[k] = nd.gaussian_filter(light[k], (0.7, 0.7, 0))
    way[k] = nd.gaussian_filter(way[k], (1.2, 1.2, 0))
r = np.random.default_rng(1)


def sheet(a):
    s = np.concatenate([np.concatenate([a[0], a[1]], 1), np.concatenate([a[2], a[3]], 1)], 0)
    s = np.clip(s * 255 + r.random(s.shape), 0, 255).astype(np.uint8)
    return Image.fromarray(s)


# --- how near the clouds are to a wall or tower standing in them: 1 at its foot, 0 from
# 2.6 m away. There the clouds take the colour the stone fades into (art/night.gd).
foot = wall | room | round_room
for q in D["rects"]:
    foot |= (X > q["x0"] - 0.15) & (X < q["x1"] + 0.15) & (Z > q["z0"] - 0.15) & (Z < q["z1"] + 0.15)
off = nd.distance_transform_edt(~foot) / PX
near = np.clip(1 - off / 2.6, 0, 1)
near = nd.gaussian_filter(near * near * (3 - 2 * near), 2.0)
Image.fromarray((near * 255).astype(np.uint8)).resize((384, 384), Image.BOX).save(os.path.join(OUT, "shore.png"), optimize=True)

sheet(np.sqrt(np.clip(light, 0, 4) / 4)).save(os.path.join(OUT, "light.png"), optimize=True)
sheet(way * 0.5 + 0.5).resize((N, N), Image.BOX).save(os.path.join(OUT, "light_way.png"), optimize=True)
print("light: most %.2f, middle of the hall %.2f, a passage %.2f" % (light.max(), light[0, N // 2, N // 2].mean(), light[0, int(at(-14)), N // 2].mean()))
