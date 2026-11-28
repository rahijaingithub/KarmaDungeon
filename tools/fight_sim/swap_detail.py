"""Detail for the baseline and the chosen candidate tables."""
import io, os
HERE = os.path.dirname(os.path.abspath(__file__))
exec(io.open(os.path.join(HERE, 'swap_search.py'), encoding='utf-8').read().split("t0 = time.time()")[0])
L = []
def out(s=''):
    L.append(s); print(s, flush=True)
T = {
 'BASELINE': (CUR_QUIZ, CUR_PUZ),
 'A puzzle rewards only': ([('Anchor', 'Big Press'), ('Fog', 'Rock'), ('Hot and Cold', 'Cover'), ('Shape-Shift', 'Sticky')], [('Push',), ('Dash', 'Stomp'), ('Hop Away',), ('Jelly', 'Heal')]),
 'A2 puzzle rewards only, other': ([('Anchor', 'Big Press'), ('Fog', 'Rock'), ('Hot and Cold', 'Cover'), ('Shape-Shift', 'Sticky')], [('Heal',), ('Dash', 'Stomp'), ('Push',), ('Jelly', 'Hop Away')]),
 'M one quiz swap + one puzzle swap': ([('Anchor', 'Big Press'), ('Fog', 'Hot and Cold'), ('Rock', 'Cover'), ('Shape-Shift', 'Sticky')], [('Stomp',), ('Hop Away', 'Heal'), ('Push',), ('Dash', 'Jelly')]),
 'C in between': ([('Big Press', 'Shape-Shift'), ('Hot and Cold', 'Fog'), ('Cover', 'Rock'), ('Sticky', 'Anchor')], [('Heal',), ('Stomp', 'Hop Away'), ('Push',), ('Dash', 'Jelly')]),
 'B best overall': ([('Cover', 'Shape-Shift'), ('Big Press', 'Fog'), ('Sticky', 'Rock'), ('Hot and Cold', 'Anchor')], [('Heal',), ('Stomp', 'Hop Away'), ('Push',), ('Dash', 'Jelly')]),
}
PAIRS = [(a, b) for a in BASIC_SHED for b in BASIC_SHIELD]
for name, (quiz, puz) in T.items():
    out(); out('### ' + name); out(fmt(quiz, puz))
    out('| Karma | Four taken (Push + Jelly start) | Random | Sensible | Perfect |'); out('|---|---|---|---|---|')
    ws = []
    for r in range(4):
        rm = tuple(quiz[r]) + tuple(puz[r])
        for k in ROOMS[r]:
            four, s = caseb(k, rm); ws.append(100 * s[0])
            out('| %s (%s) | %s | %s | %s | %s |' % (k, KARMA[k][0], ', '.join(four), pct(rate_c(four, k, 'random')), pct(s), pct(rate_c(four, k, 'perfect'))))
    out('sensible win: min %.0f, max %.0f, mean %.0f' % (min(ws), max(ws), sum(ws) / 8))
    out('Other starting pairs, sensible win % per karma (same karma order), then min / mean:')
    for pr in PAIRS:
        v = []
        for r in range(4):
            rm = tuple(quiz[r]) + tuple(puz[r])
            for k in ROOMS[r]: v.append(100 * caseb(k, rm, pr)[1][0])
        out('- %s + %s: %s | min %.0f mean %.0f' % (pr[0], pr[1], ' '.join('%2.0f' % x for x in v), min(v), sum(v) / 8))
    out('Against the arm\'s own boosted signature:')
    for r in range(4):
        rm = list(quiz[r]) + list(puz[r])
        for k in ROOMS[r]:
            sig = KARMA[k][0]
            if sig in TABLE:
                st = [m for m in rm if m not in TABLE and shed_vs(sig, m, True, False) == 0]
                out('- Room %d, %s (%s, sheds %d unshielded): stopped fully by %s' % (r + 1, k, sig, TABLE[sig][NOSH] + 2, ', '.join(st) if st else 'NOTHING in the room'))
            else:
                sh = [m for m in rm if m in TABLE]
                dead = [m for m in sh if shed_vs(m, sig, False, True) == 0]; live = ['%s %d' % (m, shed_vs(m, sig, False, True)) for m in sh if shed_vs(m, sig, False, True) > 0]
                out('- Room %d, %s (%s): dead %s; gets through: %s' % (r + 1, k, sig, ', '.join(dead) if dead else 'none', ', '.join(live) if live else 'nothing'))
pickle.dump(RC, open(CACHE_F, 'wb'))
io.open(os.path.join(HERE, 'swap_detail_results.md'), 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
