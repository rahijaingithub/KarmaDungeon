"""Make the dungeon's surface pictures (stone walls, floor slabs, plaster, wood).

Why: the approved video (DEC-090) shows soft pillow-like stone blocks, worn floor
slabs and a speckled plaster ceiling. Those were drawn by code in the dungeon
sample (prototypes/dungeon_walkthrough/index.html lines 48-77: stoneTex, slabTex,
woodTex, plasterTex). This script draws the same pictures with the same recipe, so
the game matches the video (owner, 2026-12-05: "Yes, match the video"). All artwork
stays made from code: nothing is downloaded or hand-drawn. The pictures are made
once here and kept in the game, so the browser does not spend time drawing them
at start (W-01).

usage: python tools/art_gen/make_textures.py
writes: game/assets/textures/{stone,slab,plaster,wood}.png and the cube faces
face_{p,k,kd}_{open,calm,ouch}.png (sample lines 273-293, faceTex): p is the
child's cube, k a karma cube, kd a dark karma cube, whose face is drawn light so it
stays visible (REQ-KARMA-03).
"""
import math
import os
import random

from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(__file__), "..", "..", "game", "assets", "textures")
SS = 2  # drawn at twice the size, then made smaller, for soft edges like the browser's

rng = random.Random(7)
rnd = rng.random


def canvas(w, h, colour):
    return Image.new("RGBA", (w * SS, h * SS), colour)


def finish(img, name):
    w, h = img.size
    img = img.resize((w // SS, h // SS), Image.LANCZOS).convert("RGB")
    img.save(os.path.join(OUT, name + ".png"))
    print("wrote", name, img.size)


def overlay(base, draw_fn):
    """Draws see-through shapes on their own layer, then lays it on the base."""
    layer = Image.new("RGBA", base.size, (0, 0, 0, 0))
    draw_fn(ImageDraw.Draw(layer))
    return Image.alpha_composite(base, layer)


def speckle(img, w, h, n, a):
    def fn(d):
        for _ in range(n):
            c = (0, 0, 0) if rnd() < 0.5 else (255, 255, 255)
            x, y = rnd() * w, rnd() * h
            s = 2 + rnd() * 3
            d.rectangle([x * SS, y * SS, (x + s) * SS, (y + s) * SS], fill=c + (int(255 * a),))
    return overlay(img, fn)


def crack(img, w, h, n):
    def fn(d):
        for _ in range(n):
            x, y = rnd() * w, rnd() * h
            pts = [(x * SS, y * SS)]
            for _ in range(6):
                x += (rnd() - 0.5) * 34
                y += rnd() * 22
                pts.append((x * SS, y * SS))
            d.line(pts, fill=(0, 0, 0, int(255 * 0.32)), width=int(1.6 * SS), joint="curve")
    return overlay(img, fn)


def vgrad_rounded(img, box, r, top, bottom):
    """A rounded block filled with a top-to-bottom colour change."""
    x0, y0, x1, y1 = [int(v * SS) for v in box]
    mask = Image.new("L", img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([x0, y0, x1, y1], radius=int(r * SS), fill=255)
    grad = Image.new("RGBA", img.size, (0, 0, 0, 0))
    gd = ImageDraw.Draw(grad)
    for y in range(y0, y1 + 1):
        p = (y - y0) / max(1, y1 - y0)
        c = tuple(int(top[i] + (bottom[i] - top[i]) * p) for i in range(3))
        gd.line([(x0, y), (x1, y)], fill=c + (255,))
    img.paste(grad, (0, 0), mask)


PASTEL = [(255, 238, 248), (238, 244, 255), (238, 255, 246), (255, 246, 234), (246, 240, 255)]


def stone():
    w, h = 256, 512
    img = canvas(w, h, (0x8B, 0x88, 0x98, 255))
    rows, rh = 6, h / 6
    stars = []
    for r in range(rows):
        for c in range(3):
            x = (-w / 4 if r % 2 else 0) + c * w / 2
            y = r * rh
            b = 0.84 + rnd() * 0.16
            t = PASTEL[int(rnd() * 5)]
            top = tuple(min(255, int(v * b * 1.06)) for v in t)
            bot = tuple(int(v * b * 0.86) for v in t)
            vgrad_rounded(img, (x + 5, y + 5, x + w / 2 - 5, y + rh - 5), 24, top, bot)
            # a soft shine, like a sweet
            img = overlay(img, lambda d, x=x, y=y: d.ellipse(
                [(x + w * 0.16 - w * 0.09) * SS, (y + rh * 0.24 - rh * 0.07) * SS,
                 (x + w * 0.16 + w * 0.09) * SS, (y + rh * 0.24 + rh * 0.07) * SS], fill=(255, 255, 255, 89)))
            if rnd() < 0.22:
                stars.append((x + w / 4, y + rh / 2))
    # now and then a little star carved in a block
    def carve(d):
        for cx, cy in stars:
            pts = []
            for k in range(10):
                q = 6 if k % 2 else 14
                a = -math.pi / 2 + k * math.pi / 5
                pts.append(((cx + math.cos(a) * q) * SS, (cy + math.sin(a) * q) * SS))
            pts.append(pts[0])
            d.line(pts, fill=(60, 40, 110, 56), width=3 * SS, joint="curve")
    img = overlay(img, carve)
    img = speckle(img, w, h, 900, 0.04)
    # darker at the top and a purple shade at the foot of the wall
    def shade(d):
        for y in range(h * SS):
            p = y / (h * SS)
            if p < 0.2:
                a = 0.12 * (1 - p / 0.2)
                d.line([(0, y), (w * SS, y)], fill=(0, 0, 0, int(255 * a)))
            elif p > 0.72:
                a = 0.3 * (p - 0.72) / 0.28
                d.line([(0, y), (w * SS, y)], fill=(30, 10, 60, int(255 * a)))
    img = overlay(img, shade)
    # moss and tiny flowers near the floor
    def moss(d):
        for _ in range(60):
            x, y, r = rnd() * w, h - rnd() * rnd() * 70, 5 + rnd() * 10
            d.ellipse([(x - r) * SS, (y - r) * SS, (x + r) * SS, (y + r) * SS], fill=(110, 200, 130, 77))
    img = overlay(img, moss)
    d = ImageDraw.Draw(img)
    for k in range(14):
        x, y = rnd() * w, h - 8 - rnd() * 50
        col = ["#ffd0e6", "#fff4b8", "#ffffff"][k % 3]
        for q in range(5):
            px, py = x + math.cos(q * 1.257) * 4, y + math.sin(q * 1.257) * 4
            d.ellipse([(px - 3) * SS, (py - 3) * SS, (px + 3) * SS, (py + 3) * SS], fill=col)
        d.ellipse([(x - 2.2) * SS, (y - 2.2) * SS, (x + 2.2) * SS, (y + 2.2) * SS], fill="#ffb347")
    finish(img, "stone")


def slab():
    w, h = 256, 256
    img = canvas(w, h, (0x9C, 0x9A, 0xA6, 255))
    d = ImageDraw.Draw(img)
    for r in range(2):
        for c in range(2):
            x, y = c * 128, r * 128
            b = int(222 + rnd() * 33)
            d.rounded_rectangle([(x + 4) * SS, (y + 4) * SS, (x + 124) * SS, (y + 124) * SS], radius=20 * SS, fill=(b, b, b, 255))
            img = overlay(img, lambda dd, x=x, y=y: dd.ellipse([(x + 14) * SS, (y + 18) * SS, (x + 54) * SS, (y + 34) * SS], fill=(255, 255, 255, 77)))
            d = ImageDraw.Draw(img)
    img = speckle(img, w, h, 700, 0.04)
    img = crack(img, w, h, 1)
    finish(img, "slab")


def plaster():
    w, h = 256, 256
    img = canvas(w, h, (0xE6, 0xE6, 0xEA, 255))
    img = speckle(img, w, h, 2400, 0.06)
    img = crack(img, w, h, 2)
    finish(img, "plaster")


def wood():
    w, h = 128, 256
    img = canvas(w, h, (0xE8, 0xE0, 0xD6, 255))
    def grain(d):
        for _ in range(46):
            y = rnd() * h
            a = 0.08 + rnd() * 0.2
            y1, y2, y3 = y + (rnd() - 0.5) * 12, y + (rnd() - 0.5) * 12, y + (rnd() - 0.5) * 6
            pts = []
            for i in range(21):
                t = i / 20
                # a cubic curve from (0,y) through the two middle points to (w,y3)
                yy = (1 - t) ** 3 * y + 3 * (1 - t) ** 2 * t * y1 + 3 * (1 - t) * t ** 2 * y2 + t ** 3 * y3
                pts.append((t * w * SS, yy * SS))
            d.line(pts, fill=(60, 30, 5, int(255 * a)), width=int((1 + rnd() * 2) * SS))
        for _ in range(2):
            x, y = rnd() * w, rnd() * h
            for r in range(9, 1, -2):
                d.ellipse([(x - r * 1.5) * SS, (y - r) * SS, (x + r * 1.5) * SS, (y + r) * SS], outline=(60, 30, 5, 77), width=int(1.2 * SS))
    img = overlay(img, grain)
    finish(img, "wood")


def qcurve(p0, c, p1, n=16):
    """Points along a curve from p0 to p1 bent toward c (like the browser's quadraticCurveTo)."""
    return [((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * c[0] + t * t * p1[0],
             (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * c[1] + t * t * p1[1]) for t in [i / n for i in range(n + 1)]]


def face(who, mood):
    karma = who != "p"
    ink = {"p": (0x3B, 0x25, 0x07), "k": (0x1D, 0x10, 0x40), "kd": (0xE6, 0xE9, 0xFF)}[who]
    img = Image.new("RGBA", (256 * SS, 256 * SS), (0, 0, 0, 0))
    def E(cx, cy, rx, ry):
        return [(cx - rx) * SS, (cy - ry) * SS, (cx + rx) * SS, (cy + ry) * SS]
    img = overlay(img, lambda d: [d.ellipse(E(46, 165, 22, 14), fill=(255, 105, 180, 153) if karma else (255, 95, 80, 140)),
                                  d.ellipse(E(210, 165, 22, 14), fill=(255, 105, 180, 153) if karma else (255, 95, 80, 140))])
    d = ImageDraw.Draw(img)
    lw = 9 * SS
    def line(pts):
        pts = [(x * SS, y * SS) for x, y in pts]
        d.line(pts, fill=ink, width=lw, joint="curve")
        for x, y in (pts[0], pts[-1]):
            d.ellipse([x - lw / 2, y - lw / 2, x + lw / 2, y + lw / 2], fill=ink)
    for ex, sgn in ((75, 1), (181, -1)):
        if mood == "calm":
            a0, a1 = math.pi + 0.35, 2 * math.pi - 0.35
            line([(ex + 19 * math.cos(a0 + (a1 - a0) * i / 16), 138 + 19 * math.sin(a0 + (a1 - a0) * i / 16)) for i in range(17)])
            continue
        if mood == "ouch":
            line([(ex - 20 * sgn, 112), (ex + 20 * sgn, 131), (ex - 20 * sgn, 150)])
            continue
        if karma:
            d.ellipse(E(ex, 129, 29, 33), fill=(0xFB, 0xF8, 0xFF))
        pupil = (0x1D, 0x10, 0x40) if who == "kd" else ink
        d.ellipse(E(ex, 130, 23, 28), fill=pupil)
        d.ellipse(E(ex + 8, 119, 9, 9), fill=(255, 255, 255))
    if karma and mood != "ouch":
        line([(46, 85), (98, 100)])
        line([(210, 85), (158, 100)])
        line(qcurve((115, 186), (128, 175), (141, 186)))
    elif mood == "ouch":
        line(qcurve((106, 180), (117, 168), (128, 180)) + qcurve((128, 180), (139, 192), (150, 180))[1:])
    else:
        line(qcurve((112, 170), (128, 189), (144, 170)))
    img = img.resize((256, 256), Image.LANCZOS)
    img.save(os.path.join(OUT, "face_%s_%s.png" % (who, mood)))


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    stone()
    slab()
    plaster()
    wood()
    for who in ("p", "k", "kd"):
        for mood in ("open", "calm", "ouch"):
            face(who, mood)
    print("wrote 9 faces")
