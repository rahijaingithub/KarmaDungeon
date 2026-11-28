"""Karma Dungeon fight simulation, rules as of 2026-11-27. Analysis only.

Exact enumeration, not random sampling: every legal karma line-up and every order in which
the karma can play its four moves is counted with its true probability.
Reads the energy table and the karma table from docs/COMBAT_DRAFT.md.
"""
import io, itertools, json, os, sys
from functools import lru_cache

DOC = r'D:\Jain_game_workspace\Karma Dungeon\docs\COMBAT_DRAFT.md'
OUT = os.path.dirname(os.path.abspath(__file__))
lines = io.open(DOC, encoding='utf-8').read().splitlines()

BASIC_SHED, BASIC_SHIELD = ['Push', 'Dash', 'Stomp'], ['Jelly', 'Hop Away', 'Heal']
BASIC = BASIC_SHED + BASIC_SHIELD
SPECIAL = ['Cover', 'Sticky', 'Hot and Cold', 'Big Press', 'Rock', 'Anchor', 'Fog', 'Shape-Shift']
ALL14 = BASIC + SPECIAL


def section(a, b):
    i = next(k for k, l in enumerate(lines) if l.startswith(a)); j = next(k for k, l in enumerate(lines) if k > i and l.startswith(b))
    return lines[i:j]


def cells(l):
    return [c.strip().strip('*') for c in l.strip().strip('|').split('|')]


cols, TABLE = None, {}
for l in section('## 4. ', '## 4a.'):
    if l.startswith('|'):
        c = cells(l)
        if c[0].startswith('Shedding'): cols = c[1:]
        elif cols and c[0] in ALL14: TABLE[c[0]] = dict(zip(cols, map(int, c[1:])))
NOSH = cols[-1]
assert len(TABLE) == 7 and NOSH == 'No shield'
SHED = list(TABLE)
KARMA = {}
for l in section('## 5. ', '## 6.'):
    if l.startswith('|'):
        c = cells(l)
        if len(c) >= 5 and c[1] in SPECIAL and c[3] in SPECIAL: KARMA[c[0]] = (c[1], c[3])
assert len(KARMA) == 8
ORDER = ['Jnanavaraniya', 'Darshanavaraniya', 'Mohaniya', 'Vedaniya', 'Antaraya', 'Ayu', 'Nama', 'Gotra']
ROOM = {  # section 8; the karma's arm -> moves its room gives
    'Jnanavaraniya': ['Anchor', 'Big Press', 'Push'], 'Darshanavaraniya': ['Anchor', 'Big Press', 'Push'],
    'Mohaniya': ['Fog', 'Rock', 'Hop Away', 'Heal'], 'Vedaniya': ['Fog', 'Rock', 'Hop Away', 'Heal'],
    'Antaraya': ['Hot and Cold', 'Cover', 'Stomp'], 'Ayu': ['Hot and Cold', 'Cover', 'Stomp'],
    'Nama': ['Shape-Shift', 'Sticky', 'Jelly', 'Dash'], 'Gotra': ['Shape-Shift', 'Sticky', 'Jelly', 'Dash'],
}
START = ['Push', 'Jelly']


def shed_vs(atk, dfn, ab, db):
    n = TABLE[atk][NOSH if dfn == 'Heal' else dfn]
    if db and dfn != 'Heal': n = max(0, n - 2)
    if ab and n > 0: n += 2
    return n


def resolve(pm, km, pb, kb, ep, ek):
    """pm may be None: the child has run out of moves and does nothing."""
    if pm == 'Heal': ep = min(6, ep + 3)
    if km == 'Heal': ek = min(6, ek + 3)
    pl = kl = 0
    ps, ks = pm in TABLE, km in TABLE
    if ps and ks: kl = TABLE[pm][NOSH] + (2 if pb else 0); pl = TABLE[km][NOSH] + (2 if kb else 0)
    elif ps: kl = shed_vs(pm, km, pb, kb)
    elif ks: pl = TABLE[km][NOSH] + (2 if kb else 0) if pm is None else shed_vs(km, pm, kb, pb)
    return max(0, ep - pl), max(0, ek - kl)


def karma_lineups(k):
    sig, bor = KARMA[k]
    out = []
    for three in itertools.combinations([bor] + BASIC, 3):
        lu = (sig,) + three
        if any(m in TABLE for m in lu): out.append(lu)
    return out


def legal(four):
    return any(m in TABLE for m in four)          # at least 1 Shedding move (so at most 3 Shielding)


def fight(child, klu, sig, boosted, policy):
    """Exact (win, tie, loss) for the child. The karma plays its remaining moves in a uniformly random order."""
    boosted = frozenset(boosted)

    @lru_cache(maxsize=None)
    def val(cr, kr, ep, ek):
        if ep <= 0 or ek <= 0 or not kr:
            if ep <= 0 and ek <= 0: return (0.0, 1.0, 0.0)
            if ek <= 0: return (1.0, 0.0, 0.0)
            if ep <= 0: return (0.0, 0.0, 1.0)
            return (1.0, 0, 0) if ep > ek else (0, 0, 1.0) if ep < ek else (0, 1.0, 0)

        def after(pm):
            w = t = l = 0.0
            rest_c = tuple(m for m in cr if m != pm)
            for km in kr:
                e1, e2 = resolve(pm, km, pm in boosted, km == sig, ep, ek)
                a, b, c = val(rest_c, tuple(m for m in kr if m != km), e1, e2)
                w += a; t += b; l += c
            n = len(kr); return (w / n, t / n, l / n)
        if not cr: return after(None)
        if policy == 'random':
            rs = [after(pm) for pm in cr]; n = len(rs)
            return tuple(sum(r[i] for r in rs) / n for i in range(3))
        if policy == 'perfect':                    # full look-ahead against a karma that plays at random
            return max((after(pm) for pm in cr), key=lambda r: (r[0] + 0.3 * r[1], r[0]))
        # 'sensible': one round of thought. See the report for the exact wording.
        best, bs = None, None
        for pm in cr:
            s = 0.0
            for km in kr:
                e1, e2 = resolve(pm, km, pm in boosted, km == sig, ep, ek)
                s += (e1 - ep) - (e2 - ek) + (10 if e2 <= 0 < e1 else 0) - (10 if e1 <= 0 < e2 else 0)
            if bs is None or s > bs + 1e-9: best, bs = pm, s
        return after(best)
    return val(tuple(child), tuple(klu), 6, 6)


def rate(child, k, boosted, policy):
    sig = KARMA[k][0]; lus = karma_lineups(k)
    r = [fight(child, lu, sig, boosted, policy) for lu in lus]
    return tuple(sum(x[i] for x in r) / len(r) for i in range(3))


def best_four(held, k, boosted, policy='sensible'):
    if len(held) <= 4: return tuple(held)
    cands = [c for c in itertools.combinations(held, 4) if legal(c)]
    return max(cands, key=lambda c: (lambda r: (r[0] + 0.3 * r[1], r[0]))(rate(c, k, boosted, policy)))


def pct(r): return '%2.0f / %2.0f / %2.0f' % (100 * r[0], 100 * r[1], 100 * r[2])


res = {}
L = []
def out(s=''):
    L.append(s); print(s)

out('Karma line-ups counted per karma: ' + ', '.join('%s %d' % (k, len(karma_lineups(k))) for k in ORDER))
out()
out('Q1. win / tie / loss %, child against each karma')
out('| Karma (signature) | Moves | Four taken | Random play | Sensible play | Perfect play |')
out('|---|---|---|---|---|---|')
for k in ORDER:
    sig = KARMA[k][0]
    others = [KARMA[q][0] for q in ORDER if q != k]
    held_b = START + [m for m in ROOM[k] if m not in START]
    cases = [('a: 2 start moves', START, []), ('b: start + own room', held_b, []), ('c: all 14, no Guna', ALL14, []), ('c: all 14, 7 Gunas', ALL14, others)]
    for name, held, boosted in cases:
        four = best_four(held, k, boosted)
        r = {p: rate(four, k, boosted, p) for p in ('random', 'sensible', 'perfect')}
        res[(k, name)] = dict(four=four, **r)
        out('| %s (%s) | %s | %s | %s | %s | %s |' % (k, sig, name, ', '.join(m + ('*' if m in boosted else '') for m in four), pct(r['random']), pct(r['sensible']), pct(r['perfect'])))
out()
out('Averages over the 8 karmas (win / tie / loss %):')
for name in ['a: 2 start moves', 'b: start + own room', 'c: all 14, no Guna', 'c: all 14, 7 Gunas']:
    row = []
    for p in ('random', 'sensible', 'perfect'):
        v = [res[(k, name)][p] for k in ORDER]; a = tuple(sum(x[i] for x in v) / 8 for i in range(3))
        row.append('%s %s (win %0.0f to %0.0f)' % (p, pct(a), 100 * min(x[0] for x in v), 100 * max(x[0] for x in v)))
    out('- %s: %s' % (name, '; '.join(row)))
out()

# the six possible starting pairs with 2 moves only, sensible play, average of 8 karmas
out('2 moves only, each starting pair, sensible play, average win / tie / loss % over the 8 karmas:')
for a in BASIC_SHED:
    for b in BASIC_SHIELD:
        v = [rate((a, b), k, [], 'sensible') for k in ORDER]
        out('- %s + %s: %s' % (a, b, pct(tuple(sum(x[i] for x in v) / 8 for i in range(3)))))
out()

# "any four": every legal four of the 14, random play, to compare with section 6
out('All 14 held, any legal four at random, random play (as section 6 "any four"), average over 8 karmas:')
c4 = [c for c in itertools.combinations(ALL14, 4) if legal(c)]
for label, bf in (('no Guna', lambda k: []), ('7 Gunas (not the karma being fought)', lambda k: [KARMA[q][0] for q in ORDER if q != k]), ('all 8 special moves boosted, as section 6 did', lambda k: SPECIAL)):
    tot = [0, 0, 0]
    for k in ORDER:
        for c in c4:
            r = rate(c, k, bf(k), 'random')
            for i in range(3): tot[i] += r[i]
    n = 8 * len(c4); out('- %s: %s' % (label, pct(tuple(x / n for x in tot))))
out('Best four, sensible and perfect play, all 8 special moves boosted (as section 6 "all Gunas"):')
v_s, v_p = [], []
for k in ORDER:
    four = best_four(ALL14, k, SPECIAL); v_s.append(rate(four, k, SPECIAL, 'sensible')); v_p.append(rate(four, k, SPECIAL, 'perfect'))
    out('  - %s: %s | sensible %s | perfect %s' % (k, ', '.join(four), pct(v_s[-1]), pct(v_p[-1])))
out('- average: sensible %s, perfect %s' % (pct(tuple(sum(x[i] for x in v_s) / 8 for i in range(3))), pct(tuple(sum(x[i] for x in v_p) / 8 for i in range(3)))))
out()

out('Q2. A room\'s moves against its own arm\'s boosted signature (table number -> with the karma\'s boost)')
out('| Room | Karma, boosted signature | Move from that room (or a start move) | Table | With boost | Dead? |')
out('|---|---|---|---|---|---|')
for i, (k1, k2) in enumerate([ORDER[0:2], ORDER[2:4], ORDER[4:6], ORDER[6:8]]):
    for k in (k1, k2):
        sig = KARMA[k][0]
        for m in list(dict.fromkeys(ROOM[k] + START)):
            tag = '' if m in ROOM[k] else ' (start move)'
            if sig not in TABLE and m in TABLE:
                t, b = TABLE[m][sig], shed_vs(m, sig, False, True)
                out('| %d | %s, %s | %s%s sheds | %d | %d | %s |' % (i + 1, k, sig, m, tag, t, b, 'DEAD' if b == 0 else ''))
            elif sig in TABLE and m not in TABLE:
                t, b = TABLE[sig][NOSH if m == 'Heal' else m], shed_vs(sig, m, True, False)
                out('| %d | %s, %s | child shields with %s%s, child loses | %d | %d | %s |' % (i + 1, k, sig, m, tag, t, b, 'full stop' if b == 0 else ''))
io.open(os.path.join(OUT, 'results.md'), 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
