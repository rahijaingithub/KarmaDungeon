"""Draw the cubes' faces.

The approved video's faces (DEC-090; sample lines 273-293, faceTex), drawn by the same
recipe but larger and smoother, with a soft shine in the eyes. All artwork stays made
from code. The surfaces (stone, wood, ...) are made by make_surfaces.py.

usage: python tools/art_gen/make_textures.py
writes: game/assets/textures/face_{p,k,kd}_{open,calm,ouch}.png: p is the child's cube,
k a karma cube, kd a dark karma cube, whose face is drawn light so it stays visible
(REQ-KARMA-03).
"""
import math
import os

from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "game", "assets", "textures")
SIZE = 512
SS = 6      # drawn on a 256 grid at six times the size, then made smaller, for soft edges


def overlay(base, draw_fn):
    """Draws see-through shapes on their own layer, then lays it on the base."""
    layer = Image.new("RGBA", base.size, (0, 0, 0, 0))
    draw_fn(ImageDraw.Draw(layer))
    return Image.alpha_composite(base, layer)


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
    img = img.filter(ImageFilter.GaussianBlur(3.5 * SS))      # the cheeks melt into the cube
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
        # A lighter lower half, a big shine above and a small one below: a wet, living eye.
        low = tuple(min(255, int(c * 1.0 + a)) for c, a in zip(pupil, (74, 44, 40) if not karma else (58, 44, 110)))
        for n in range(14):
            f = n / 13
            c = tuple(int(p + (q - p) * f) for p, q in zip(pupil, low))
            d.ellipse(E(ex, 139 + f * 3, 17 * (1 - f * 0.45), 16 * (1 - f * 0.5)), fill=c)
        d.ellipse(E(ex + 8, 118, 9.5, 10), fill=(255, 255, 255))
        d.ellipse(E(ex - 8, 143, 4, 4.5), fill=(255, 255, 255))
    if karma and mood != "ouch":
        line([(46, 85), (98, 100)])
        line([(210, 85), (158, 100)])
        line(qcurve((115, 186), (128, 175), (141, 186)))
    elif mood == "ouch":
        line(qcurve((106, 180), (117, 168), (128, 180)) + qcurve((128, 180), (139, 192), (150, 180))[1:])
    else:
        line(qcurve((112, 170), (128, 189), (144, 170)))
    img = img.resize((SIZE, SIZE), Image.LANCZOS)
    img.save(os.path.join(OUT, "face_%s_%s.png" % (who, mood)))


if __name__ == "__main__":
    for who in ("p", "k", "kd"):
        for mood in ("open", "calm", "ouch"):
            face(who, mood)
    print("wrote 9 faces")
