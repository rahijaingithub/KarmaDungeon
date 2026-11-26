"""Karma Dungeon fight simulation, rules as of 2026-11-18.
4 rounds, 6 energy each, blind picks, both loadouts visible, a move is used once.
Karma: its signature (boosted) + 3 random from the 6 basics and its borrowed move, at least 1 attack.
Player: holds N moves, takes 4 into the fight (at least 1 attack).
Boost: only special moves. Attack +2 if it does any damage; defend blocks 2 more; block first.
Assumptions not stated by the owner: Heal applies before damage in the round and cannot pass 6;
both cubes at 0 in the same round is a tie.
"""
import random, itertools, sys
T = {
 'Push':     dict(Jelly=1, Hop=0, Rock=0, Anchor=0, Fog=1, Shift=2),
 'Dash':     dict(Jelly=1, Hop=2, Rock=0, Anchor=1, Fog=0, Shift=2),
 'Stomp':    dict(Jelly=0, Hop=3, Rock=1, Anchor=2, Fog=0, Shift=0),
 'Cover':    dict(Jelly=2, Hop=2, Rock=2, Anchor=0, Fog=1, Shift=0),
 'Sticky':   dict(Jelly=2, Hop=0, Rock=1, Anchor=2, Fog=0, Shift=1),
 'HotCold':  dict(Jelly=3, Hop=0, Rock=3, Anchor=2, Fog=2, Shift=1),
 'BigPress': dict(Jelly=0, Hop=3, Rock=2, Anchor=0, Fog=3, Shift=0),
}
BASE = dict(Push=2, Dash=2, Stomp=3, Cover=2, Sticky=2, HotCold=3, BigPress=3)
ATT = set(T); BASICS = ['Push', 'Dash', 'Stomp', 'Jelly', 'Hop', 'Heal']
SPECIAL = {'Cover', 'Sticky', 'HotCold', 'BigPress', 'Rock', 'Anchor', 'Fog', 'Shift'}
KARMA = {  # name: (signature, borrowed)
 'Jnanavaraniya': ('Cover', 'Fog'), 'Darshanavaraniya': ('Fog', 'Cover'), 'Mohaniya': ('Sticky', 'HotCold'),
 'Antaraya': ('Rock', 'Anchor'), 'Vedaniya': ('HotCold', 'Sticky'), 'Ayu': ('Anchor', 'Rock'),
 'Nama': ('Shift', 'BigPress'), 'Gotra': ('BigPress', 'Shift'),
}
HP = 6
def hit(atk, ab, dfn, db):
    """Energy the defender loses. dfn None or 'Heal' = no defence."""
    if dfn is None or dfn == 'Heal' or dfn in ATT:
        return BASE[atk] + (2 if ab else 0)
    d = T[atk][dfn]
    if db: d = max(0, d - 2)          # block first
    if ab and d > 0: d += 2
    return d
CACHE = {}
def resolve(pm, pb, km, kb):
    """Returns (player loses, karma loses, player heals, karma heals)."""
    key = (pm, pb, km, kb)
    if key not in CACHE:
        dp = hit(km, kb, pm, pb) if km in ATT else 0
        dk = hit(pm, pb, km, kb) if pm in ATT else 0
        CACHE[key] = (dp, dk, 3 if pm == 'Heal' else 0, 3 if km == 'Heal' else 0)
    return CACHE[key]
def karma_loadout(k, rng):
    sig, bor = KARMA[k]
    while True:
        pick = [sig] + rng.sample(BASICS + [bor], 3)
        if any(m in ATT for m in pick): return pick, sig
def fight(pmoves, pboost, k, rng, smart=True):
    kleft, sig = karma_loadout(k, rng)
    pleft = list(pmoves); php = khp = HP
    for _ in range(4):
        km = rng.choice(kleft)
        if not pleft: pm = None
        elif smart:
            best, bv = None, -99
            for m in pleft:
                v = 0
                for kk in kleft:
                    dp, dk, hp_, _ = resolve(m, m in pboost, kk, kk == sig)
                    v += dk - dp + min(hp_, HP - php)
                if v > bv: best, bv = m, v
            pm = best
        else: pm = rng.choice(pleft)
        kleft.remove(km)
        if pm: pleft.remove(pm)
        dp, dk, h1, h2 = resolve(pm, pm in pboost, km, km == sig)
        php = min(HP, php + h1) - dp; khp = min(HP, khp + h2) - dk
        if php <= 0 or khp <= 0: break
    if php <= 0 and khp <= 0: return 'T'
    if khp <= 0: return 'W'
    if php <= 0: return 'L'
    return 'W' if php > khp else 'L' if php < khp else 'T'
def rate(moves, boost, k, n, rng, smart=True):
    w = t = 0
    for _ in range(n):
        r = fight(moves, boost, k, rng, smart); w += r == 'W'; t += r == 'T'
    return w / n, t / n
def loadouts(held):
    if len(held) <= 4: return [tuple(held)]
    return [c for c in itertools.combinations(held, 4) if any(m in ATT for m in c)]
# the order moves are gained: start, then rooms 1 to 4 (quiz moves, then puzzle moves)
ORDER = ['Push', 'Jelly', 'Cover', 'Fog', 'Sticky', 'HotCold', 'Stomp', 'Hop', 'Rock', 'Anchor', 'Dash', 'Shift', 'BigPress', 'Heal']
NSEL, NEVAL = int(sys.argv[1]) if len(sys.argv) > 1 else 120, 2000
rng = random.Random(11)
print('held | best four, no Guna: win/tie (range over karmas) | best four, all Gunas | random four, no Guna | random four, all Gunas')
for n in range(2, 15):
    held = ORDER[:n]; row = []
    for gunas in (False, True):
        boost = set(m for m in held if m in SPECIAL) if gunas else set()
        ws, ts, picks = [], [], []
        for k in KARMA:
            ls = loadouts(held)
            if len(ls) > 1:
                scored = sorted(ls, key=lambda l: -rate(l, boost, k, NSEL, rng)[0])[:4]
                scored = sorted(scored, key=lambda l: -rate(l, boost, k, 600, rng)[0])
                best = scored[0]
            else: best = ls[0]
            w, t = rate(best, boost, k, NEVAL, rng); ws.append(w); ts.append(t); picks.append((k, best))
        row.append((sum(ws) / 8, sum(ts) / 8, min(ws), max(ws), picks))
    rnd = []
    for gunas in (False, True):
        boost = set(m for m in held if m in SPECIAL) if gunas else set()
        w = t = 0; N = 6000
        ls = loadouts(held)
        for i in range(N):
            k = list(KARMA)[i % 8]; r = fight(rng.choice(ls), boost, k, rng, smart=False); w += r == 'W'; t += r == 'T'
        rnd.append((w / N, t / N))
    a, b = row
    print(f"{n:2d} | {a[0]:4.0%} / {a[1]:3.0%} ({a[2]:.0%}-{a[3]:.0%}) | {b[0]:4.0%} / {b[1]:3.0%} ({b[2]:.0%}-{b[3]:.0%}) | {rnd[0][0]:4.0%} / {rnd[0][1]:3.0%} | {rnd[1][0]:4.0%} / {rnd[1][1]:3.0%}", flush=True)
    if n in (4, 8, 14):
        for k, best in b[4]: print('      all Gunas, best four vs', k, ':', ', '.join(best))
