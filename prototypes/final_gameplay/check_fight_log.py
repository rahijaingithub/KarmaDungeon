"""Checks prototypes/final_gameplay/fight_log.json against docs/COMBAT_DRAFT.md.

The energy table (section 4) and each karma's signature, borrowed move and Guna (section 5)
are read straight from the document, so this check shares no numbers with the page that
played the fights. Run: python check_fight_log.py
"""
import io, json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
DOC = os.path.join(HERE, '..', '..', 'docs', 'COMBAT_DRAFT.md')
LOG = os.path.join(HERE, 'fight_log.json')

BASIC = ['Push', 'Dash', 'Stomp', 'Jelly', 'Hop Away', 'Heal']
SPECIAL = ['Cover', 'Sticky', 'Hot and Cold', 'Big Press', 'Rock', 'Anchor', 'Fog', 'Shape-Shift']
ALL14 = BASIC + SPECIAL

lines = io.open(DOC, encoding='utf-8').read().splitlines()


def section(start, stop):
    a = next(i for i, l in enumerate(lines) if l.startswith(start))
    b = next(i for i, l in enumerate(lines) if i > a and l.startswith(stop))
    return lines[a:b]


def cells_of(line):
    return [c.strip().strip('*') for c in line.strip().strip('|').split('|')]


cols, TABLE = None, {}
for line in section('## 4. ', '## 4a.'):
    if not line.startswith('|'):
        continue
    c = cells_of(line)
    if c[0].startswith(('Attack', 'Shedding')):
        cols = c[1:]
    elif cols and c[0] in ALL14:
        TABLE[c[0]] = dict(zip(cols, [int(x) for x in c[1:]]))
assert len(TABLE) == 7 and len(cols) == 7, (TABLE, cols)
NOSHIELD = cols[-1]                              # "No shield" (was "No defence")
assert NOSHIELD.lower().startswith('no '), NOSHIELD
SHED = list(TABLE)

KARMA = {}
for line in section('## 5. ', '## 6.'):
    if line.startswith('|'):
        c = cells_of(line)
        if len(c) >= 5 and c[1] in SPECIAL and c[3] in SPECIAL:
            KARMA[c[0]] = {'sig': c[1], 'borrow': c[3], 'guna': c[4]}
assert len(KARMA) == 8, KARMA

# the shared brief: the child's four moves, and the order of the run
BRIEF = {
    'F1': ('Jnanavaraniya', ['Push', 'Big Press', 'Jelly', 'Anchor'], 'win'),
    'F2': ('Darshanavaraniya', ['Push', 'Big Press', 'Jelly', 'Anchor'], 'win'),
    'F3a': ('Mohaniya', ['Push', 'Big Press', 'Jelly', 'Rock'], 'lose'),
    'F3b': ('Mohaniya', ['Big Press', 'Push', 'Fog', 'Heal'], 'win'),
    'F4': ('Antaraya', ['Hot and Cold', 'Stomp', 'Fog', 'Heal'], 'win'),
    'F5': ('Ayu', ['Hot and Cold', 'Cover', 'Rock', 'Hop Away'], 'win'),
    'F6': ('Vedaniya', ['Stomp', 'Big Press', 'Anchor', 'Heal'], 'win'),
    'F7': ('Nama', ['Sticky', 'Hot and Cold', 'Shape-Shift', 'Jelly'], 'win'),
    'F8': ('Gotra', ['Dash', 'Sticky', 'Shape-Shift', 'Rock'], 'win'),
}
ORDER = ['F1', 'F2', 'F3a', 'F3b', 'F4', 'F5', 'F6', 'F7', 'F8']


def shed_vs(atk, dfn, atk_boost, def_boost):
    n = TABLE[atk][NOSHIELD if dfn == 'Heal' else dfn]
    if def_boost and dfn != 'Heal':
        n = max(0, n - 2)                        # a boosted shield blocks 2 more, and blocks first
    if atk_boost and n > 0:
        n += 2                                   # a boosted shedding move sheds 2 more whenever it sheds any
    return n


log = json.load(io.open(LOG, encoding='utf-8'))
fights = {f['fight']: f for f in log['fights']}
bad = []
used_by_child, used_by_karma, defeated = set(), set(), []
rows = 0
for fid in ORDER:
    f = fights.get(fid)
    if not f:
        bad.append(f'{fid}: missing')
        continue

    def err(msg):
        bad.append(f'{fid}: {msg}')
    karma, lineup, want = BRIEF[fid]
    k = KARMA[karma]
    if f['karma'] != karma: err('wrong karma')
    if f['youMoves'] != lineup: err(f"child's moves {f['youMoves']} differ from the brief {lineup}")
    if f.get('error'): err(f"page error {f['error']}")
    km = f['karmaMoves']
    if len(set(km)) != 4: err('karma must take four different moves')
    if k['sig'] not in km: err('karma did not take its signature')
    if any(m not in [k['sig'], k['borrow']] + BASIC for m in km): err(f'karma took a move outside its set: {km}')
    for who, mv in (('child', lineup), ('karma', km)):
        if not any(m in SHED for m in mv): err(f'{who} has no shedding move')
        if sum(m not in SHED for m in mv) > 3: err(f'{who} has more than 3 shielding moves')
    held_sigs = {KARMA[x]['sig']: KARMA[x]['guna'] for x in defeated}
    if f['gunasHeld'] != [KARMA[x]['guna'] for x in defeated]: err(f"Gunas held {f['gunasHeld']} differ from the run order")
    e = {'you': 6, 'karma': 6}
    seen_y, seen_k = set(), set()
    over = False
    for i, r in enumerate(f['rounds']):
        rows += 1
        if over: err(f'round {i + 1} played after the fight was over')
        if r['round'] != i + 1 or i >= 4: err('bad round number')
        y, q = r['you'], r['karma']
        if y not in lineup or y in seen_y: err(f'round {i + 1}: child used {y} twice or does not hold it')
        if q not in km or q in seen_k: err(f'round {i + 1}: karma used {q} twice or does not hold it')
        seen_y.add(y); seen_k.add(q); used_by_child.add(y); used_by_karma.add(q)
        yb = y in SPECIAL and y in held_sigs
        qb = q == k['sig']
        if r['youBoosted'] != yb: err(f'round {i + 1}: child boost should be {yb}')
        if r['karmaBoosted'] != qb: err(f'round {i + 1}: karma boost should be {qb}')
        shown = f"{held_sigs[y]} ({y})" if yb else y          # a boosted move takes its Guna's name
        if r.get('youShownAs') != shown: err(f"round {i + 1}: move shown as {r.get('youShownAs')}, should be {shown}")
        if r['energyBefore'] != e: err(f"round {i + 1}: energy before {r['energyBefore']} should be {e}")
        yh = min(3, 6 - e['you']) if y == 'Heal' else 0
        qh = min(3, 6 - e['karma']) if q == 'Heal' else 0
        yl = ql = 0
        if y in SHED and q in SHED:
            ql = TABLE[y][NOSHIELD] + (2 if yb else 0); yl = TABLE[q][NOSHIELD] + (2 if qb else 0)
        elif y in SHED:
            ql = shed_vs(y, q, yb, qb)
        elif q in SHED:
            yl = shed_vs(q, y, qb, yb)
        e = {'you': max(0, e['you'] + yh - yl), 'karma': max(0, e['karma'] + qh - ql)}
        got = (r['youHeal'], r['karmaHeal'], r['youLose'], r['karmaLose'])
        if got != (yh, qh, yl, ql): err(f'round {i + 1} ({y} against {q}): page gave heal/lose {got}, the table gives {(yh, qh, yl, ql)}')
        if r['energyAfter'] != e: err(f"round {i + 1}: energy after {r['energyAfter']} should be {e}")
        if r['energyShown'] != e: err(f"round {i + 1}: the pips showed {r['energyShown']}, should be {e}")
        over = e['you'] <= 0 or e['karma'] <= 0
    if not over and len(f['rounds']) != 4: err('fight stopped early with nobody at 0')
    res = 'tie' if (e['you'] <= 0 and e['karma'] <= 0) else 'win' if e['karma'] <= 0 else 'lose' if e['you'] <= 0 else 'win' if e['you'] > e['karma'] else 'lose' if e['you'] < e['karma'] else 'tie'
    if f['result'] != res or res != want: err(f"result {f['result']}, rules give {res}, wanted {want}")
    if f['finalEnergy'] != e: err('final energy differs')
    if k['sig'] not in seen_k: err('karma never used its signature')
    if res == 'win':
        if f['gunaFreedOnWin'] != k['guna']: err('wrong Guna name')
        defeated.append(karma)
    print(f"{fid:4} {karma:17} {res:5} you {e['you']} karma {e['karma']}  rounds {len(f['rounds'])}  clip {f.get('clipSeconds')} s")

missing = [m for m in ALL14 if m not in used_by_child]
if missing: bad.append(f'moves the child never used: {missing}')
print('rounds checked:', rows)
print('moves used by the child:', len(used_by_child), 'of 14;  by a karma:', len(used_by_karma), 'of 14', [m for m in ALL14 if m not in used_by_karma])
print('karmas defeated in order:', defeated)
if bad:
    print('PROBLEMS:')
    for b in bad: print('  ', b)
    sys.exit(1)
print('ALL CHECKS PASSED')
