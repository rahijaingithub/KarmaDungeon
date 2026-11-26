"""Draws the dungeon plan as a flat picture, from the same layout numbers as index.html."""
from PIL import Image, ImageDraw, ImageFont
W, H, S, OX, OY = 1900, 1700, 15, 950, 1090
DU, DV, UC0, UC1, AL = 13.5, 15.5, 24.5, 30, 33   # dot room middle, combat room walls, arm length (as in index.html)
def F(size, bold=True):
    return ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf" if bold else "C:/Windows/Fonts/segoeui.ttf", size)
img = Image.new("RGB", (W, H), "#12162b"); g = ImageDraw.Draw(img)
ARMS = [
    dict(d=(0, -1), b=(1, 0), tint="#6f7fd8", pair=("Jnanavaraniya", "Darshanavaraniya"), sig=("Cover", "Fog"), guna=("Anant Gyan", "Anant Darshan"), quiz="Cover, Fog", puzzle="Push, Jelly"),
    dict(d=(1, 0), b=(0, 1), tint="#d86f9c", pair=("Mohaniya", "Vedaniya"), sig=("Sticky", "Hot and Cold"), guna=("Samyaktva", "Avyabadhatva"), quiz="Sticky, Hot and Cold", puzzle="Stomp, Hop Away"),
    dict(d=(0, 1), b=(-1, 0), tint="#4fb7a5", pair=("Antaraya", "Ayu"), sig=("Rock", "Anchor"), guna=("Anant Virya", "Avagahanatva"), quiz="Rock, Anchor", puzzle="Dash"),
    dict(d=(-1, 0), b=(0, -1), tint="#d9a441", pair=("Nama", "Gotra"), sig=("Shape-Shift", "Big Press"), guna=("Sukshmatva", "Agurulaghutva"), quiz="Shape-Shift, Big Press", puzzle="Heal"),
]
def mix(c1, c2, k):
    a = [int(c1[i:i+2], 16) for i in (1, 3, 5)]; b = [int(c2[i:i+2], 16) for i in (1, 3, 5)]
    return "#%02x%02x%02x" % tuple(round(a[i] + (b[i] - a[i]) * k) for i in range(3))
def P(a, u, v): return (a["d"][0]*u + a["b"][0]*v, a["d"][1]*u + a["b"][1]*v)
def px(p): return (OX + p[0]*S, OY + p[1]*S)
def rect(a, u0, u1, v0, v1, fill, outline="#cfc8ff", width=4):
    p, q = px(P(a, u0, v0)), px(P(a, u1, v1))
    box = [min(p[0], q[0]), min(p[1], q[1]), max(p[0], q[0]), max(p[1], q[1])]
    g.rectangle(box, fill=fill, outline=outline, width=width); return box
def text_c(xy, s, font, fill="#10131f", spacing=4):
    g.multiline_text(xy, s, font=font, fill=fill, anchor="mm", align="center", spacing=spacing)
def door(a, u, v, along_u):
    c = px(P(a, u, v)); r = 1.1 * S
    horiz = (a["d"][0] != 0) == along_u            # is the door opening horizontal on the page
    g.rectangle([c[0]-r, c[1]-5, c[0]+r, c[1]+5] if horiz else [c[0]-5, c[1]-r, c[0]+5, c[1]+r], fill="#f6ecd4")
for i, a in enumerate(ARMS):
    corr = mix(a["tint"], "#2a2f55", 0.45)
    rect(a, 5, AL, -1.5, 1.5, corr, outline=corr); rect(a, UC1, AL, -1.5, AL, corr, outline=corr)
    for k in (0, 1):
        vc = (DV - 4, DV + 4)[k]
        cb = rect(a, UC0, UC1, vc - 3.25, vc + 3.25, mix(a["tint"], "#ffffff", 0.2))
        text_c(((cb[0]+cb[2])/2, (cb[1]+cb[3])/2), "COMBAT\n" + a["pair"][k] + "\nSig: " + a["sig"][k], F(10))
        door(a, UC1, vc, False)
    ex = (3.6**2 - 2.5**2) ** 0.5
    isl = mix(a["tint"], "#ffffff", 0.55)
    for (pu0, pu1, pv) in ((DU - 4.0, DU - 2.2, DV), (DU + 1.0, DU + ex + 0.5, DV - 2.5), (DU + 1.0, DU + ex + 0.5, DV + 2.5)):   # stone landings under the bridge ends
        rect(a, pu0, pu1, pv - 1, pv + 1, isl, outline="#e9c46a", width=3)
    for (u0, v0, u1, v1) in ((1.5, DV, DU - 4.0, DV), (DU + ex + 0.5, DV - 2.5, UC0, DV - 2.5), (DU + ex + 0.5, DV + 2.5, UC0, DV + 2.5)):   # rope bridges
        q0, q1 = px(P(a, u0, v0)), px(P(a, u1, v1)); g.line([q0, q1], fill="#c79a5a", width=14)
        n = 12
        for t in range(1, n):
            cx, cy = q0[0] + (q1[0]-q0[0])*t/n, q0[1] + (q1[1]-q0[1])*t/n
            g.line([(cx-7, cy-7), (cx+7, cy+7)] if False else ([(cx, cy-7), (cx, cy+7)] if abs(q1[0]-q0[0]) > abs(q1[1]-q0[1]) else [(cx-7, cy), (cx+7, cy)]), fill="#6b4420", width=2)
    c = px(P(a, DU, DV)); R = 3.6 * S
    g.ellipse([c[0]-R, c[1]-R, c[0]+R, c[1]+R], fill=mix(a["tint"], "#ffffff", 0.55), outline="#e9c46a", width=5)
    text_c(c, "QUIZ + PUZZLE\nQuiz: " + a["quiz"].replace(", ", ",\n") + "\nPuzzle: " + a["puzzle"].replace(", ", ",\n"), F(11))
    lab = px(P(a, DU - 2, DV + 9.5))
    text_c(lab, 'ARM %d' % (i+1) + chr(10) + a['pair'][0] + chr(10) + '+ ' + a['pair'][1], F(18), fill=a['tint'])
# central hall
h0, h1 = px((-5, -5)), px((5, 5)); g.rectangle([h0[0], h0[1], h1[0], h1[1]], fill="#f1e3c4", outline="#cfc8ff", width=4)
for r, c in ((4.4, "#b3261e"), (3.6, "#1f4b57"), (2.7, "#f1e3c4")):
    g.ellipse([OX - r*S, OY - r*S, OX + r*S, OY + r*S], fill=c)
text_c((OX, OY), "CENTRAL\nHALL", F(17), fill="#3a2408")
for a in ARMS:                                    # hall doors
    c = px(P(a, 5, 0)); r = 1.5 * S
    g.rectangle([c[0]-r, c[1]-5, c[0]+r, c[1]+5] if a["d"][0] == 0 else [c[0]-5, c[1]-r, c[0]+5, c[1]+r], fill="#f1e3c4")
KARMA_COL = ["#3f6fd8", "#8a5bd6", "#d6408f", "#e0672f", "#2f9e5b", "#a9a52a", "#1fa3a3", "#8a5a3a"]
for ai, a in enumerate(ARMS):                     # lamps beside each arm's door, each in its karma's colour
    for k, v in enumerate((-2.4, 2.4)):
        c = px(P(a, 4.3, v)); g.ellipse([c[0]-9, c[1]-9, c[0]+9, c[1]+9], fill=KARMA_COL[ai*2+k], outline="#10131f", width=2)
# Siddhashila
for x in (-5, 0, 5):
    c = px((x, -42)); g.ellipse([c[0]-22, c[1]-22, c[0]+22, c[1]+22], fill="#e9c46a")
c = px((0, -54)); R = 8 * S
g.arc([c[0]-R, c[1]-R, c[0]+R, c[1]+R], 20, 160, fill="#e9c46a", width=24)
d = px((0, -53)); g.ellipse([d[0]-16, d[1]-16, d[0]+16, d[1]+16], fill="#fff3c0")
g.multiline_text(px((11, -54)), "SIDDHASHILA\nThe soul rises here\nat the end.", font=F(22), fill="#e9c46a", spacing=6)
g.text((40, 30), "Karma Dungeon: dungeon plan (sample, not approved)", font=F(34), fill="#fbeccb")
legend = ["12 rooms: 4 quiz + puzzle rooms, 8 combat rooms (one per karma).",
          "The 2 combat rooms of an arm sit inside its bend. Its quiz + puzzle room sits on the dot.",
          "12 rope bridges: each dot room to its 2 combat rooms and to the next arm.",
          "All doors are open from the start. The child chooses the order.",
          "Central hall: start point, save point, 8 Guna lamps.",
          "Each lamp has its karma's colour and headgear. It lights when that karma is defeated.",
          "Kevalgyan glow: after Jnanavaraniya, Darshanavaraniya,",
          "    Mohaniya and Antaraya are defeated.",
          "The clock runs only inside the 8 combat rooms."]
for i, s in enumerate(legend): g.text((40, 88 + i * 26), s, font=F(20, False), fill="#d7dcf5")
img.save("dungeon_plan.png"); print("saved")
