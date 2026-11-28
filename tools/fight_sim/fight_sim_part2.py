"""Part 2: the numbers for comparing with section 6, and the dead match-up table.
"Any four" uses random sampling (400,000 fights per setting); the rest is exact."""
import io, itertools, os, random, re, sys
src = io.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'fight_sim.py'), encoding='utf-8').read()
exec(src.split("res = {}")[0])                    # the rules and helpers only, not the long run
L = []
def out(s=''):
    L.append(s); print(s, flush=True)
random.seed(20261127)
N = 400000
c4 = [c for c in itertools.combinations(ALL14, 4) if legal(c)]
LU = {k: karma_lineups(k) for k in ORDER}
out('All 14 held, any legal four at random, random play, average over the 8 karmas, %d sampled fights per line:' % N)
for label, bf in (('no Guna', lambda k: ()), ('7 Gunas (not the karma being fought)', lambda k: tuple(KARMA[q][0] for q in ORDER if q != k)), ('all 8 special moves boosted, as section 6 did', lambda k: tuple(SPECIAL))):
    w = t = l = 0
    for _ in range(N):
        k = random.choice(ORDER); sig = KARMA[k][0]; b = bf(k)
        cm = list(random.choice(c4)); km = list(random.choice(LU[k])); random.shuffle(cm); random.shuffle(km)
        ep = ek = 6
        for i in range(4):
            ep, ek = resolve(cm[i], km[i], cm[i] in b, km[i] == sig, ep, ek)
            if ep <= 0 or ek <= 0: break
        if (ep <= 0 and ek <= 0) or (ep > 0 and ek > 0 and ep == ek): t += 1
        elif ek <= 0 or (ep > 0 and ep > ek): w += 1
        else: l += 1
    out('- %s: %.1f / %.1f / %.1f' % (label, 100 * w / N, 100 * t / N, 100 * l / N))
out()
out('Best four, all 8 special moves boosted (as section 6 "all Gunas"), exact:')
vs, vp = [], []
for k in ORDER:
    four = best_four(ALL14, k, SPECIAL); vs.append(rate(four, k, SPECIAL, 'sensible')); vp.append(rate(four, k, SPECIAL, 'perfect'))
    out('- %s: %s | sensible %s | perfect %s' % (k, ', '.join(four), pct(vs[-1]), pct(vp[-1])))
out('- average: sensible %s, perfect %s' % (pct(tuple(sum(x[i] for x in vs) / 8 for i in range(3))), pct(tuple(sum(x[i] for x in vp) / 8 for i in range(3)))))
out()
# room (b) with the best four picked for PERFECT play, and what a random four of the room's moves does
out('Case b again: best four chosen for perfect play; and any legal four of start + room moves, random play (exact):')
for k in ORDER:
    held = START + [m for m in ROOM[k] if m not in START]
    four = best_four(held, k, [], 'perfect')
    cands = [c for c in itertools.combinations(held, min(4, len(held))) if legal(c)]
    rs = [rate(c, k, [], 'random') for c in cands]
    out('- %s: perfect-play best four %s -> %s | any four, random play %s' % (k, ', '.join(four), pct(rate(four, k, [], 'perfect')), pct(tuple(sum(x[i] for x in rs) / len(rs) for i in range(3)))))
out()
out('Q2. A room\'s moves against its own arm\'s boosted signature (table number -> with the karma\'s boost)')
out('| Room | Karma, boosted signature | Move | Table | With boost | Note |')
out('|---|---|---|---|---|---|')
for i, pair in enumerate([ORDER[0:2], ORDER[2:4], ORDER[4:6], ORDER[6:8]]):
    for k in pair:
        sig = KARMA[k][0]
        for m in list(dict.fromkeys(ROOM[k] + START)):
            tag = '' if m in ROOM[k] else ' (start move)'
            if sig not in TABLE and m in TABLE:
                tb, b = TABLE[m][sig], shed_vs(m, sig, False, True)
                out('| %d | %s, %s | %s%s sheds | %d | %d | %s |' % (i + 1, k, sig, m, tag, tb, b, 'DEAD' if b == 0 else ''))
            elif sig in TABLE and m not in TABLE:
                tb, b = TABLE[sig][NOSH if m == 'Heal' else m], shed_vs(sig, m, True, False)
                out('| %d | %s, %s | child shields with %s%s; child loses | %d | %d | %s |' % (i + 1, k, sig, m, tag, tb, b, 'full stop' if b == 0 else ''))
io.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'results_part2.md'), 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
