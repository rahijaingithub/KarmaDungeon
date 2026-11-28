"""Search every re-arrangement of the room-to-move table. Analysis only.
Measure: for each karma, sensible-play win % with Push + Jelly plus all moves of its arm's room (case b)."""
import io, itertools, json, os, pickle, sys, time
HERE = os.path.dirname(os.path.abspath(__file__))
exec(io.open(os.path.join(HERE, 'fight_sim.py'), encoding='utf-8').read().split("res = {}")[0])
L = []
def out(s=''):
    L.append(s); print(s, flush=True)

ROOMS = [ORDER[0:2], ORDER[2:4], ORDER[4:6], ORDER[6:8]]
PUZ_SHAPE = [1, 2, 1, 2]
CUR_QUIZ = [('Anchor', 'Big Press'), ('Fog', 'Rock'), ('Hot and Cold', 'Cover'), ('Shape-Shift', 'Sticky')]
CUR_PUZ = [('Push',), ('Hop Away', 'Heal'), ('Stomp',), ('Dash', 'Jelly')]

CACHE_F = os.path.join(HERE, 'rate_cache.pkl')
RC = pickle.load(open(CACHE_F, 'rb')) if os.path.exists(CACHE_F) else {}
def rate_c(four, k, policy='sensible'):
    key = (k, tuple(sorted(four)), policy)
    if key not in RC: RC[key] = rate(tuple(sorted(four)), k, [], policy)
    return RC[key]
def best4(held, k):
    held = sorted(set(held))
    if len(held) <= 4: return tuple(held)
    return max((c for c in itertools.combinations(held, 4) if legal(c)), key=lambda c: (lambda r: (r[0] + 0.3 * r[1], r[0]))(rate_c(c, k)))
BC = {}
def caseb(k, room_moves, start=('Push', 'Jelly')):
    key = (k, frozenset(room_moves), start)
    if key not in BC:
        four = best4(list(start) + list(room_moves), k); BC[key] = (four, rate_c(four, k))
    return BC[key]

def partitions(items, shape):                    # all ways to deal the items into rooms of the given sizes
    if not shape: yield (); return
    for c in itertools.combinations(items, shape[0]):
        rest = [x for x in items if x not in c]
        for p in partitions(rest, shape[1:]): yield (c,) + p

def score(quiz, puz):
    wins = []
    for r in range(4):
        rm = quiz[r] + puz[r]
        for k in ROOMS[r]: wins.append(100 * caseb(k, rm)[1][0])
    return wins
def key_of(w):
    inband = sum(25 <= x <= 70 for x in w)
    return (round(min(w)), -round(max(w) - min(w)), inband, sum(w))
def room_has_shed(quiz, puz): return all(any(m in TABLE for m in quiz[r] + puz[r]) for r in range(4))
def fmt(quiz, puz): return ' | '.join('R%d quiz %s; puzzle %s' % (r + 1, ', '.join(quiz[r]), ', '.join(puz[r])) for r in range(4))
def nmoved(quiz, puz):
    cq = sum(len(set(quiz[r]) - set(CUR_QUIZ[r])) for r in range(4)); cp = sum(len(set(puz[r]) - set(CUR_PUZ[r])) for r in range(4))
    return cq, cp

t0 = time.time()
PUZ = list(partitions(BASIC, PUZ_SHAPE)); QUIZ = list(partitions(SPECIAL, [2, 2, 2, 2]))
out('Puzzle arrangements: %d. Quiz arrangements: %d. Both together: %d.' % (len(PUZ), len(QUIZ), len(PUZ) * len(QUIZ)))
base = score(CUR_QUIZ, CUR_PUZ)
out('BASELINE ' + fmt(CUR_QUIZ, CUR_PUZ)); out('  wins %s  min %.0f max %.0f' % (' '.join('%.0f' % x for x in base), min(base), max(base)))

def run(name, combos, top=8):
    rows = []
    n = 0
    for q, p in combos:
        n += 1
        w = score(q, p)
        rows.append((key_of(w), w, q, p, room_has_shed(q, p)))
    rows.sort(key=lambda r: r[0], reverse=True)
    out(); out('== %s: %d tables scored ==' % (name, n))
    shown = 0
    for kkey, w, q, p, sh in rows:
        if not sh: continue
        out('min %2.0f in-band %d spread %2.0f | %s | moved quiz %d puzzle %d | %s' % (min(w), kkey[2], max(w) - min(w), ' '.join('%2.0f' % x for x in w), *nmoved(q, p), fmt(q, p)))
        shown += 1
        if shown >= top: break
    pickle.dump(RC, open(CACHE_F, 'wb'))
    return rows

r1 = run('PUZZLE REWARDS ONLY', [(tuple(CUR_QUIZ), p) for p in PUZ])
r2 = run('QUIZ REWARDS ONLY', [(q, tuple(CUR_PUZ)) for q in QUIZ])
r3 = run('BOTH', [(q, p) for q in QUIZ for p in PUZ], top=15)
# fewest moves changed among the tables that reach near the best worst-case
bestmin = max(r[0][0] for r in r3 if r[4])
out(); out('Best worst-karma win over all tables with a Shedding move in every room: %d%%' % bestmin)
for thresh in (bestmin, bestmin - 3, bestmin - 6, 25, 20):
    cands = [r for r in r3 if r[4] and r[0][0] >= thresh]
    cands.sort(key=lambda r: (sum(nmoved(r[2], r[3])) + nmoved(r[2], r[3])[0], r[0][1] * -1, -r[0][2]))
    out('- cheapest tables with worst karma >= %d%% (%d such tables):' % (thresh, len(cands)))
    for kkey, w, q, p, sh in cands[:4]:
        out('    moved quiz %d puzzle %d | min %2.0f in-band %d spread %2.0f | %s | %s' % (*nmoved(q, p), min(w), kkey[2], max(w) - min(w), ' '.join('%2.0f' % x for x in w), fmt(q, p)))
out('time %.0f s' % (time.time() - t0))
pickle.dump(RC, open(CACHE_F, 'wb'))
pickle.dump({'r1': r1[:50], 'r2': r2[:50], 'r3': r3[:2000]}, open(os.path.join(HERE, 'search_rows.pkl'), 'wb'))
io.open(os.path.join(HERE, 'swap_search_results.md'), 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
