# Final gameplay video: the nine fight clips

Working notes by Claude (helper "fights"), 2026-11-23. Not a design document.
Made from `fight_log.json`, which the page wrote while each clip was recorded.

- Page: `prototypes/move_samples/index.html?fight=F1` (also F2, F3a, F3b, F4, F5, F6, F7, F8).
- Clips: `prototypes/move_samples/videos/final_fights/<fight>.mp4`, 960x540, 20 frames per second, no sound.
- Rules: `docs/COMBAT_DRAFT.md` sections 1, 2, 4, 4a and 5 (current). 6 energy each, 4 rounds, each move once,
  blind choice, Heal first and never above 6, a boosted shield blocks first, a cube at 0 is defeated,
  more energy wins after four rounds.
- Only the choice of move in each round is scripted. Every number below was worked out by the page from the
  energy table and the boost rules, and checked again by `check_fight_log.py`, which reads the table from the document.
- A star marks a boosted move: the karma's own signature, or the child's copy of the signature of a karma already
  defeated. The child's boosted move is shown under its Guna's name, with the old name small underneath.

## Summary

| Fight | Karma | The karma's four moves | Result | Final energy (you, karma) | How it ended | Clip |
|---|---|---|---|---|---|---|
| F1 | Jnanavaraniya | Cover *, Stomp, Push, Hop Away | Won | 2, 1 | More energy after 4 rounds | 59.1 s |
| F2 | Darshanavaraniya | Fog *, Dash, Jelly, Cover | Won | 5, 4 | More energy after 4 rounds | 50.6 s |
| F3a | Mohaniya | Sticky *, Hot and Cold, Jelly, Dash | Lost | 0, 4 | Child at 0 in round 4 | 54.2 s |
| F3b | Mohaniya | Sticky *, Hot and Cold, Dash, Hop Away | Won | 3, 1 | More energy after 4 rounds | 57.5 s |
| F4 | Antaraya | Rock *, Stomp, Push, Dash | Won | 4, 0 | Karma at 0 in round 4 | 59.8 s |
| F5 | Ayu | Anchor *, Push, Stomp, Dash | Won | 4, 2 | More energy after 4 rounds | 59.4 s |
| F6 | Vedaniya | Hot and Cold *, Sticky, Hop Away, Push | Won | 4, 0 | Karma at 0 in round 3 | 51.6 s |
| F7 | Nama | Shape-Shift *, Big Press, Dash, Heal | Won | 1, 0 | Karma at 0 in round 4 | 61.1 s |
| F8 | Gotra | Big Press *, Stomp, Push, Jelly | Won | 3, 0 | Karma at 0 in round 4 | 55.7 s |

- Moves used by the child across the nine fights: 14 of 14 (Push, Jelly, Anchor, Big Press, Rock, Fog, Heal, Hot and Cold, Stomp, Hop Away, Cover, Sticky, Shape-Shift, Dash).
- Moves used by a karma across the nine fights: 14 of 14.
- Every karma uses its signature move at least once.
- The child loses energy in every fight. Close wins: F1 (2 to 1), F2 (5 to 4), F7 (1 to 0).
- Total combat clock over the nine clips: 339 seconds.

## F1: Jnanavaraniya (signature Cover)

- The child's four moves: Push, Big Press, Jelly, Anchor.
- The karma's four moves: Cover *, Stomp, Push, Hop Away.
- Gunas already freed: none.

| Round | Child | Karma | What the rules give | Energy after (you, karma) |
|---|---|---|---|---|
| 1 | Push | Cover * | both shed: karma loses 2, child loses 4 | 2, 4 |
| 2 | Jelly | Stomp | child loses 0 | 2, 4 |
| 3 | Anchor | Push | child loses 0 | 2, 4 |
| 4 | Big Press | Hop Away | karma loses 3 | 2, 1 |

Result: Won, by more energy after four rounds. Final energy: child 2, karma 1. Combat clock 41 s. Clip 59.1 s.
Guna freed: Anant Gyan.

Captions shown after each round:

1. Your Push sheds 2 energy from the karma. / The karma's Cover takes 4 energy from you.
2. Your Jelly soaks up the Stomp. No energy lost.
3. Your Anchor cannot be moved by the Push. No energy lost.
4. Your Big Press gets past the karma's Hop Away and sheds 3 energy.

## F2: Darshanavaraniya (signature Fog)

- The child's four moves: Push, Big Press, Jelly, Anchor.
- The karma's four moves: Fog *, Dash, Jelly, Cover.
- Gunas already freed: Anant Gyan.

| Round | Child | Karma | What the rules give | Energy after (you, karma) |
|---|---|---|---|---|
| 1 | Jelly | Dash | child loses 1 | 5, 6 |
| 2 | Big Press | Fog * | karma loses 1 | 5, 5 |
| 3 | Push | Jelly | karma loses 1 | 5, 4 |
| 4 | Anchor | Cover | child loses 0 | 5, 4 |

Result: Won, by more energy after four rounds. Final energy: child 5, karma 4. Combat clock 33 s. Clip 50.6 s.
Guna freed: Anant Darshan.

Captions shown after each round:

1. The karma's Dash gets past your Jelly. You lose 1 energy.
2. Your Big Press gets past the karma's Fog and sheds 1 energy.
3. Your Push gets past the karma's Jelly and sheds 1 energy.
4. Your Anchor stays put under the Cover. No energy lost.

## F3a: Mohaniya (signature Sticky)

- The child's four moves: Push, Big Press, Jelly, Rock.
- The karma's four moves: Sticky *, Hot and Cold, Jelly, Dash.
- Gunas already freed: Anant Gyan, Anant Darshan.

| Round | Child | Karma | What the rules give | Energy after (you, karma) |
|---|---|---|---|---|
| 1 | Big Press | Jelly | karma loses 0 | 6, 6 |
| 2 | Push | Dash | both shed: karma loses 2, child loses 2 | 4, 4 |
| 3 | Rock | Sticky * | child loses 3 | 1, 4 |
| 4 | Jelly | Hot and Cold | child loses 3 | 0, 4 |

Result: Lost (kid mode: nothing is taken), by a cube at 0 energy. Final energy: child 0, karma 4. Combat clock 39 s. Clip 54.2 s.

Captions shown after each round:

1. The karma's Jelly soaks up your Big Press. No energy lost.
2. Your Push sheds 2 energy from the karma. / The karma's Dash takes 2 energy from you.
3. The karma's Sticky gets past your Rock. You lose 3 energy.
4. The karma's Hot and Cold gets past your Jelly. You lose 3 energy.

## F3b: Mohaniya (signature Sticky)

- The child's four moves: Big Press, Push, Fog *, Heal.
- The karma's four moves: Sticky *, Hot and Cold, Dash, Hop Away.
- Gunas already freed: Anant Gyan, Anant Darshan.

| Round | Child | Karma | What the rules give | Energy after (you, karma) |
|---|---|---|---|---|
| 1 | Anant Darshan (Fog) * | Hot and Cold | child loses 0 | 6, 6 |
| 2 | Push | Sticky * | both shed: karma loses 2, child loses 4 | 2, 4 |
| 3 | Heal | Dash | child heals 3; child loses 2 | 3, 4 |
| 4 | Big Press | Hop Away | karma loses 3 | 3, 1 |

Result: Won, by more energy after four rounds. Final energy: child 3, karma 1. Combat clock 38 s. Clip 57.5 s.
Guna freed: Samyaktva.

Captions shown after each round:

1. Your boosted Anant Darshan (Fog) blocks all of the Hot and Cold. No energy lost.
2. Your Push sheds 2 energy from the karma. / The karma's Sticky takes 4 energy from you.
3. You rest and get 3 energy back. The karma's Dash takes 2 energy from you.
4. Your Big Press gets past the karma's Hop Away and sheds 3 energy.

## F4: Antaraya (signature Rock)

- The child's four moves: Hot and Cold, Stomp, Fog *, Heal.
- The karma's four moves: Rock *, Stomp, Push, Dash.
- Gunas already freed: Anant Gyan, Anant Darshan, Samyaktva.

| Round | Child | Karma | What the rules give | Energy after (you, karma) |
|---|---|---|---|---|
| 1 | Hot and Cold | Stomp | both shed: karma loses 3, child loses 3 | 3, 3 |
| 2 | Heal | Rock * | child heals 3; both shield: no energy lost | 6, 3 |
| 3 | Anant Darshan (Fog) * | Push | child loses 0 | 6, 3 |
| 4 | Stomp | Dash | both shed: karma loses 3, child loses 2 | 4, 0 |

Result: Won, by a cube at 0 energy. Final energy: child 4, karma 0. Combat clock 40 s. Clip 59.8 s.
Guna freed: Anant Virya.

Captions shown after each round:

1. Your Hot and Cold sheds 3 energy from the karma. / The karma's Stomp takes 3 energy from you.
2. You rest and get 3 energy back. The karma's Rock has nothing to stop.
3. Your boosted Anant Darshan (Fog) blocks all of the Push. No energy lost.
4. The karma's Dash takes 2 energy from you. / Your Stomp sheds 3 energy from the karma.

## F5: Ayu (signature Anchor)

- The child's four moves: Hot and Cold, Cover *, Rock *, Hop Away.
- The karma's four moves: Anchor *, Push, Stomp, Dash.
- Gunas already freed: Anant Gyan, Anant Darshan, Samyaktva, Anant Virya.

| Round | Child | Karma | What the rules give | Energy after (you, karma) |
|---|---|---|---|---|
| 1 | Hop Away | Push | child loses 0 | 6, 6 |
| 2 | Hot and Cold | Anchor * | karma loses 0 | 6, 6 |
| 3 | Anant Virya (Rock) * | Stomp | child loses 0 | 6, 6 |
| 4 | Anant Gyan (Cover) * | Dash | both shed: karma loses 4, child loses 2 | 4, 2 |

Result: Won, by more energy after four rounds. Final energy: child 4, karma 2. Combat clock 39 s. Clip 59.4 s.
Guna freed: Avagahanatva.

Captions shown after each round:

1. Your Hop Away jumps clear of the Push. No energy lost.
2. The karma's boosted Anchor blocks all of your Hot and Cold. No energy lost.
3. Your boosted Anant Virya (Rock) blocks all of the Stomp. No energy lost.
4. Your Anant Gyan (Cover) sheds 4 energy from the karma. / The karma's Dash takes 2 energy from you.

## F6: Vedaniya (signature Hot and Cold)

- The child's four moves: Stomp, Big Press, Anchor *, Heal.
- The karma's four moves: Hot and Cold *, Sticky, Hop Away, Push.
- Gunas already freed: Anant Gyan, Anant Darshan, Samyaktva, Anant Virya, Avagahanatva.

| Round | Child | Karma | What the rules give | Energy after (you, karma) |
|---|---|---|---|---|
| 1 | Big Press | Sticky | both shed: karma loses 3, child loses 2 | 4, 3 |
| 2 | Avagahanatva (Anchor) * | Hot and Cold * | child loses 0 | 4, 3 |
| 3 | Stomp | Hop Away | karma loses 3 | 4, 0 |

Result: Won, by a cube at 0 energy. Final energy: child 4, karma 0. Combat clock 32 s. Clip 51.6 s.
Guna freed: Avyabadhatva.

Captions shown after each round:

1. Your Big Press sheds 3 energy from the karma. / The karma's Sticky takes 2 energy from you.
2. Your boosted Avagahanatva (Anchor) blocks all of the Hot and Cold. No energy lost.
3. Your Stomp gets past the karma's Hop Away and sheds 3 energy.

## F7: Nama (signature Shape-Shift)

- The child's four moves: Sticky *, Hot and Cold *, Shape-Shift, Jelly.
- The karma's four moves: Shape-Shift *, Big Press, Dash, Heal.
- Gunas already freed: Anant Gyan, Anant Darshan, Samyaktva, Anant Virya, Avagahanatva, Avyabadhatva.

| Round | Child | Karma | What the rules give | Energy after (you, karma) |
|---|---|---|---|---|
| 1 | Samyaktva (Sticky) * | Dash | both shed: karma loses 4, child loses 2 | 4, 2 |
| 2 | Shape-Shift | Shape-Shift * | both shield: no energy lost | 4, 2 |
| 3 | Jelly | Heal | karma heals 3; both shield: no energy lost | 4, 5 |
| 4 | Avyabadhatva (Hot and Cold) * | Big Press | both shed: karma loses 5, child loses 3 | 1, 0 |

Result: Won, by a cube at 0 energy. Final energy: child 1, karma 0. Combat clock 41 s. Clip 61.1 s.
Guna freed: Sukshmatva.

Captions shown after each round:

1. Your Samyaktva (Sticky) sheds 4 energy from the karma. / The karma's Dash takes 2 energy from you.
2. Both use a shielding move. Nothing happens.
3. The karma rests and gets 3 energy back. Your Jelly has nothing to stop.
4. The karma's Big Press takes 3 energy from you. / Your Avyabadhatva (Hot and Cold) sheds 5 energy from the karma.

## F8: Gotra (signature Big Press)

- The child's four moves: Dash, Sticky *, Shape-Shift *, Rock *.
- The karma's four moves: Big Press *, Stomp, Push, Jelly.
- Gunas already freed: Anant Gyan, Anant Darshan, Samyaktva, Anant Virya, Avagahanatva, Avyabadhatva, Sukshmatva.

| Round | Child | Karma | What the rules give | Energy after (you, karma) |
|---|---|---|---|---|
| 1 | Dash | Stomp | both shed: karma loses 2, child loses 3 | 3, 4 |
| 2 | Anant Virya (Rock) * | Big Press * | child loses 0 | 3, 4 |
| 3 | Sukshmatva (Shape-Shift) * | Push | child loses 0 | 3, 4 |
| 4 | Samyaktva (Sticky) * | Jelly | karma loses 4 | 3, 0 |

Result: Won, by a cube at 0 energy. Final energy: child 3, karma 0. Combat clock 36 s. Clip 55.7 s.
Guna freed: Agurulaghutva.

Captions shown after each round:

1. Your Dash sheds 2 energy from the karma. / The karma's Stomp takes 3 energy from you.
2. Your boosted Anant Virya (Rock) blocks all of the Big Press. No energy lost.
3. Your boosted Sukshmatva (Shape-Shift) blocks all of the Push. No energy lost.
4. Your Samyaktva (Sticky) gets past the karma's Jelly and sheds 4 energy.
