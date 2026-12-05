"""Writes worked fights from the fight simulator (TECHNICAL_DESIGN.md 2.8, guard 3).

Runs only the rule part of tools/fight_sim/fight_sim.py (everything before its first
report line), so the energies come from the simulator's own resolve(). The GUT test
game/tests/test_sim_fights.gd plays the same fights through game/rules/ and must get
the same energies. Run: python tools/checks/make_sim_fights.py
"""
import io, itertools, json, os, random

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
src = io.open(os.path.join(ROOT, 'tools', 'fight_sim', 'fight_sim.py'), encoding='utf-8').read()
rules_part = src[:src.index("out('Karma line-ups counted")]
sim = {'__file__': os.path.join(ROOT, 'tools', 'fight_sim', 'fight_sim.py')}
exec(compile(rules_part, 'fight_sim.py', 'exec'), sim)

rnd = random.Random(20261205)
fights = []
for karma in sim['ORDER']:
    sig = sim['KARMA'][karma][0]
    lineups = sim['karma_lineups'](karma)
    for n in range(12):
        size = [4, 4, 4, 3, 2, 1][n % 6]
        while True:
            child = rnd.sample(sim['ALL14'], size)
            if sim['legal'](child):
                break
        boosted = [m for m in child if m in sim['SPECIAL'] and rnd.random() < 0.5]
        klu = list(rnd.choice(lineups))
        rnd.shuffle(klu)
        rnd.shuffle(child)
        ep = ek = 6
        rounds = []
        for i in range(4):
            pm = child[i] if i < len(child) else None
            km = klu[i]
            ep, ek = sim['resolve'](pm, km, pm in boosted, km == sig, ep, ek)
            rounds.append({'child': pm or '', 'karma': km, 'child_energy': ep, 'karma_energy': ek})
            if ep == 0 or ek == 0:
                break
        fights.append({'karma': karma, 'child_four': child, 'boosted': boosted, 'rounds': rounds})
out = os.path.join(ROOT, 'game', 'tests', 'data', 'sim_fights.json')
json.dump({'_source': 'tools/checks/make_sim_fights.py from tools/fight_sim/fight_sim.py', 'fights': fights},
          io.open(out, 'w', encoding='utf-8', newline='\n'), indent=1)
print('%d worked fights written to %s' % (len(fights), out))
