"""Compares the game's tables with the approved documents (TECHNICAL_DESIGN.md 2.8, guard 1).

Reads the energy table and the karma table from docs/COMBAT_DRAFT.md (the same way
tools/fight_sim/fight_sim.py does) and the move list from docs/REQUIREMENTS.md, then
compares them with game/data/*.json. Prints every difference. Exit code 0 means none.
Run: python tools/checks/check_tables.py
"""
import io, json, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DOCS, DATA = os.path.join(ROOT, 'docs'), os.path.join(ROOT, 'game', 'data')


def lines_of(name):
    return io.open(os.path.join(DOCS, name), encoding='utf-8').read().splitlines()


def section(lines, a, b):
    i = next(k for k, l in enumerate(lines) if l.startswith(a))
    j = next(k for k, l in enumerate(lines) if k > i and l.startswith(b))
    return lines[i:j]


def cells(l):
    return [c.strip().strip('*').strip('`') for c in l.strip().strip('|').split('|')]


def data(name):
    return json.load(io.open(os.path.join(DATA, name + '.json'), encoding='utf-8'))


diffs = []
combat = lines_of('COMBAT_DRAFT.md')

# 1. The energy table (COMBAT_DRAFT.md section 4) against energy_table.json.
cols, doc_table = None, {}
for l in section(combat, '## 4. ', '## 4a.'):
    if l.startswith('|'):
        c = cells(l)
        if c[0].startswith('Shedding'):
            cols = c[1:]
        elif cols and len(c) == len(cols) + 1 and all(x.isdigit() for x in c[1:]):
            doc_table[c[0]] = [int(x) for x in c[1:]]
et = data('energy_table')
if cols != et['columns']:
    diffs.append('energy table columns: document %s, game %s' % (cols, et['columns']))
for row in sorted(set(doc_table) | set(et['rows'])):
    if doc_table.get(row) != et['rows'].get(row):
        diffs.append('energy table row %s: document %s, game %s' % (row, doc_table.get(row), et['rows'].get(row)))

# 2. The karma table (COMBAT_DRAFT.md section 5) against karmas.json.
doc_k = {}
for l in section(combat, '## 5. ', '## 6.'):
    if l.startswith('|'):
        c = cells(l)
        if len(c) == 6 and c[0] not in ('Karma', '---'):
            doc_k[c[0]] = {'signature': c[1], 'borrowed': c[3], 'guna': c[4]}
        if len(c) == 5 and c[4].startswith('#'):
            doc_k.setdefault(c[0], {})['colour'] = c[4]
game_k = {k['name']: k for k in data('karmas')['karmas']}
for name in sorted(set(doc_k) | set(game_k)):
    for field in ('signature', 'borrowed', 'guna', 'colour'):
        a, b = doc_k.get(name, {}).get(field), game_k.get(name, {}).get(field)
        if a != b:
            diffs.append('karma %s %s: document %s, game %s' % (name, field, a, b))

# 3. The 14 moves (REQUIREMENTS.md REQ-MOVE-02) against moves.json.
req = lines_of('REQUIREMENTS.md')
doc_m = {}
for l in section(req, '**REQ-MOVE-02.**', '**REQ-MOVE-03.**'):
    if l.startswith('|'):
        c = cells(l)
        if len(c) == 4 and c[1] in ('Shedding', 'Shielding'):
            doc_m[c[0]] = (c[1].lower(), c[2].lower(), int(c[3]) if c[3].isdigit() else None)
game_m = {m['name']: (m['group'], m['kind'], m.get('sheds')) for m in data('moves')['moves']}
for name in sorted(set(doc_m) | set(game_m)):
    if doc_m.get(name) != game_m.get(name):
        diffs.append('move %s: document %s, game %s' % (name, doc_m.get(name), game_m.get(name)))

# 4. Which room gives which move (REQ-MOVE-04) against rooms.json.
doc_r = {}
for l in section(req, '**REQ-MOVE-04.**', '**REQ-MOVE-05.**'):
    if l.startswith('|'):
        c = cells(l)
        if len(c) == 3 and c[0].isdigit():
            doc_r[int(c[0])] = sorted([x.strip() for x in c[1].split(',')] + [x.strip() for x in c[2].split(',')])
for r in data('rooms')['rooms']:
    got = sorted(set(list(r['quiz'].values()) + list(r['ways'].values())))
    if doc_r.get(r['number']) != got:
        diffs.append('room %d moves: document %s, game %s' % (r['number'], doc_r.get(r['number']), got))

for d in diffs:
    print(d)
print('%d differences.' % len(diffs))
sys.exit(1 if diffs else 0)
