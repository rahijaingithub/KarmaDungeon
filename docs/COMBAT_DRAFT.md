# Karma Dungeon — Combat Draft

**Status: Updated to owner decisions up to 2026-11-25. Section 8 (which room gives
which move) and the note on section 6 were brought up to date on 2026-11-27 for
DEC-055, DEC-056 and DEC-070. Other sections still carry open points that were
settled on 2026-11-27; see `REQUIREMENTS.md` Part 3.**

- The owner approved the combat design in this document (the 14 moves, the energy each
  one sheds and the table) on the approval checklist on 2026-11-22.
- Sections 1 to 5 and 7 to 12 are **current**. Section 6 is the latest simulation and is
  current, with one limit noted at its top. Sections 6-old, 6b and 6a are **superseded**
  and kept only as history.
- The owner's own words are in `IDEATION.md`, which stays the source of truth. Where this
  document goes beyond a decision, it says "Claude's reading, not confirmed" or "Claude's
  proposal, not approved".
- All numbers were checked only by simulation, never by a child playing.
- The game will be built in Godot 4 (owner, 2026-11-23), which is used to make both a
  web version and a Windows program (owner, 2026-11-25: "Go with Godot 4 and use godot
  to create both web version and exe version"). Playing from a web link with nothing to
  install: "Yes, it is a must".

**Words used here (owner, 2026-11-23):** the two move groups are **Shedding moves** (was
"attack moves") and **Shielding moves** (was "defend moves"). Older quotes from the owner
keep the old words. Following the same change, this document says a shedding move "sheds
energy" where it used to say "damage". Claude's working rule for on-screen text, not
approved: the screen never shows the words attack, defend, damage, hit, hurt, beat or
kill.

## 1. Rules the owner has stated (current)

Fight basics:

- Fights are turn based, and look like cute combat. They must be cute and soft, not
  aggressive or violent.
- Every fight is 4 rounds long. Each cube brings 4 moves and each move can be used only
  once in a fight.
- Each cube starts a fight with 6 energy.
- Moves are chosen blind. Both sides can see all the moves remaining on both sides, and
  nothing else.
- If all moves are used and nobody is at 0 energy, the cube with more energy wins.
- On a tie in energy: restart the match or exit the room. A tie costs nothing.
- Karmas do not get stronger as the player collects Gunas.

Moves held and moves taken into a fight:

- The player can hold all 14 moves. There is no cap on moves held (the old cap of 8 was
  removed permanently on 2026-11-18). A fight still uses only 4 of them.
- Either side may take 4 Shedding moves, or up to 3 Shielding moves. At least 1 Shedding
  move is mandatory for both sides in every fight.
- The karma always takes its signature move and picks its other three at random.
- A player with no Shedding move cannot enter a combat room; the game tells them why.
- The player wins moves in the four quiz and puzzle rooms. Which room gives which move
  is in section 8.
- Healing is a Shielding move.

Starting moves (owner, 2026-11-15 and 2026-11-21):

- At the start of a run the player selects one basic Shedding move and one basic
  Shielding move. Push and Jelly are the default if nothing is selected or time runs out.
- The time to choose is 20 seconds in both kid mode and standard mode.
- The screen shows a countdown timer at the side. It does not show the words "You have
  20 seconds to choose".
- The player is weak at first and is expected to lose; solving the quiz and puzzle rooms
  unlocks moves.
- The screen offers the six basic moves: Push, Dash, Stomp (Shedding) and Jelly, Hop
  Away, Heal (Shielding), each with a short preview of the move. This is how start
  screens v5 work, which the owner approved on the checklist on 2026-11-22. The owner
  asked about it on 2026-11-21 ("I thought we have 14 moves?") and has not answered
  Claude's explanation separately.

Choosing 4 moves before a fight (owner, 2026-11-21; sample approved 2026-11-22):

- Before each fight with a karma, if the player holds more than 4 moves, a pop-up lets
  them choose their 4 moves from their inventory.
- With 4 moves or fewer there is no pop-up; the cube fights with all it has.
- At least 1 Shedding move must be chosen.
- The moves from the last fight are shown already chosen in the selected moves area at
  the bottom of the pop-up. The child can tap a move to take it out or put it in.
- The pop-up has a 20 second countdown ring. When time runs out, the last fight's 4 moves
  are used. (The owner accepted "a time limit" on 2026-11-21; the 20 second ring is in
  the sample the owner approved on the checklist.)
- Not decided: what is used when time runs out before the first fight in which the
  pop-up appears, or when a move from the last fight has since been lost. Claude's
  proposal, not approved: fill the empty places with the first moves in the inventory,
  keeping at least 1 Shedding move.

Showing a newly unlocked move (owner, 2026-11-21; sample approved 2026-11-22; the "New
move" card approved on the checklist, 2026-11-25):

- When the player unlocks a move they do not already have, the game shows the cube doing
  the move once, with the move's name and a one-line description, then a button to
  carry on.
- A move the player already has, won again, shows no sample.

Signature moves and Gunas:

- Each karma has one signature move plus other moves. The signature is a Shedding move
  for four karmas and a Shielding move for the other four.
- Defeating a karma frees its Guna. The Guna becomes the player's companion. Gunas do
  not fight.
- A Guna turns the player's copy of its karma's signature move into a player signature
  move (boosted). A player can hold several boosted moves.
- Only the eight special moves can be boosted. The six basic moves, Heal included, never
  are: "No heal boost as no karma offers it. Only those can be boosted which you get
  after karma defeat" (owner, 2026-11-18).
- The karma's own signature move is boosted too when the karma uses it (owner agreed,
  2026-11-18).
- A boosted move takes the Guna's glow (owner, 2026-11-19) and the Guna's name (owner,
  2026-11-22). See section 5.

Cost of losing (owner, 2026-11-18):

- Standard mode only: after losing a fight the player loses one move, provided they
  still hold at least 4 moves afterwards. If the loss would leave fewer than 4, no move
  is removed. So a move is lost only when the player holds 5 or more.
- The move lost is random, but never the player's last Shedding move.
- Kid mode has no cost for losing.
- A tie costs nothing in either mode.

Modes:

- Kid mode and standard mode differ in the language used. Other differences the owner
  has decided are listed in section 10.

## 2. How a round works (current; approved with the combat design, 2026-11-22)

1. Both cubes pick one unused move at the same time, then both are revealed.
2. **Shedding move against Shielding move:** the Shedding move sheds the energy shown in
   the table in section 4.
3. **Shedding move against Shedding move:** both cubes lose the full "no shield" energy.
4. **Shielding move against Shielding move:** nothing happens (Heal still heals).
5. A cube at 0 energy is defeated. A defeated karma cube becomes dust and its Guna is
   freed. (Decided by the owner, 2026-11-23: "I accept for defeated karma to become
   dust." This replaces the earlier "pops into sparkles".)

How a karma cube shows that it has lost energy (owner, 2026-11-23):

- The karma cube does not wince. Its karma falls away like dust.
- The karma cube keeps its size: "I recommend do not make it smaller".
- The karma cube keeps its calm, normal face.
- Claude's working note, not approved: the dust is dark bits of the karma's own colour;
  the player's cube may still show its "ouch" face when it loses energy. The owner said
  on 2026-11-23 that the karma acting on the player "is not a concern".

Details that came with the approved combat design but that the owner has never stated
separately:

- Heal is applied before that round's energy loss, and cannot raise energy above 6.
- Both cubes reaching 0 energy in the same round is a tie.

Withdrawn after the owner's rulings: "fight length equals the player's moves"
(rejected), "kid mode shows the karma's move" (moves are blind), a starting energy of 10
(the owner set 6), and the 8-move fight.

## 3. The moves (current)

Fourteen moves: seven Shedding moves and seven Shielding moves. Six are basic moves. Eight
are special moves, each the signature of one karma. The player starts with two basic
moves (section 1) and wins the rest in the four quiz and puzzle rooms (section 8).

| Move | Group | Energy it sheds | What it looks like | Kind |
|---|---|---|---|---|
| Push | Shedding | 2 | Slides in and shoves | Basic |
| Dash | Shedding | 2 | Quick zoom and bonk | Basic |
| Stomp | Shedding | 3 | Hops high and lands with a boing | Basic |
| Cover | Shedding | 2 | A cloth is thrown over the other cube; the covered cube wanders about and walks into the pillar by the back wall; the camera follows it | Special |
| Sticky | Shedding | 2 | Glues itself on and will not let go | Special |
| Hot and Cold | Shedding | 3 | Touches the other cube; flames rise on it, then it freezes and the ice cracks. Nothing is thrown | Special |
| Big Press | Shedding | 3 | Grows huge and leans down | Special |
| Jelly | Shielding | — | Turns soft and see-through; the bump dents it, it wobbles and settles, and the other cube bounces off | Basic |
| Hop Away | Shielding | — | Jumps clear | Basic |
| Heal | Shielding | — | Rests and glows; restores 3 energy, gives no protection | Basic |
| Rock | Shielding | — | Turns to solid stone (grey-brown in the samples) | Special |
| Anchor | Shielding | — | Turns into rusty iron with rust spots and patches; too heavy to move. No physical anchor is shown | Special |
| Fog | Shielding | — | Hides in a puff of mist | Special |
| Shape-Shift | Shielding | — | Flattens or stretches out of the way | Special |

Status of the move looks:

- **Cover:** accepted by the owner on 2026-11-18 ("Cover looks fine"), following the
  owner's own direction. Sample: `prototypes/move_samples/videos/cover_wander_and_bump.mp4`.
- **Hot and Cold:** works by touch, with flames, then ice that cracks, and no thrown
  ball (owner, 2026-11-18).
- **Cover, Anchor, Jelly, Hot and Cold as reworked:** approved on the checklist on
  2026-11-22. Anchor and Jelly changed again after that; see the next two points.
- **Anchor:** must not show a physical anchor (owner, 2026-11-18). The cube turns a rusty
  iron colour (owner, 2026-11-23) with rust spots and patches (owner, 2026-11-23), in
  the colour and patch style of the owner's two photos:
  `docs/reference_screenshots/owner_rusty_iron_chain.jpg` and
  `owner_rusty_iron_chain_2.jpg`. Claude's reading of the photos, not confirmed: matte,
  mottled red-brown and brighter orange rust, dark pits and clusters of dark maroon
  specks, a little worn grey steel; soft blotches, not sharp spots. The owner said
  "Alright all good now" on 2026-11-23; Claude reads this as approval of the look in
  `prototypes/move_samples/videos/anchor_rust_v4.mp4` (reading not confirmed).
- **Rock:** "Rock colour is fine" (owner, 2026-11-23). Rock and Anchor must be easy to
  tell apart by colour.
- **Jelly:** the owner said on 2026-11-22 that the Jelly preview "does not feel like
  jelly". It was redrawn as described in the table, and the owner then said "It's
  better". Claude's reading, not confirmed: the new Jelly look is accepted.
- **Camera:** the camera is not fixed during a move; it can move around the room (owner,
  2026-11-18). The fight camera and where the cubes stand are **not approved** and are
  being reworked (owner, 2026-11-25); see section 12.
- All 14 moves in their current looks, with the dust reaction and the rusty Anchor, are
  in `prototypes/move_samples/videos/moves_attacks_v2.mp4` and `moves_defends_v2.mp4`
  (file names are older than the new group names).

## 4. Energy table (current; approved 2026-11-22, with the owner's two changes of 2026-11-18)

Energy each Shedding move sheds against each Shielding move. "No shield" applies when
the other cube also used a Shedding move, or chose Heal. ("No shield" was "No defence";
the new wording is Claude's.)

| Shedding ↓ / Shielding → | Jelly | Hop Away | Rock | Anchor | Fog | Shape-Shift | No shield |
|---|---|---|---|---|---|---|---|
| **Push** | 1 | 0 | 0 | 0 | 1 | 2 | 2 |
| **Dash** | 1 | 2 | 0 | 1 | 0 | 2 | 2 |
| **Stomp** | 0 | 3 | 1 | 2 | 0 | 0 | 3 |
| **Cover** | 2 | 2 | 2 | 0 | 1 | 0 | 2 |
| **Sticky** | 2 | 0 | 1 | 2 | 0 | 1 | 2 |
| **Hot and Cold** | 3 | 0 | 3 | 2 | 2 | 1 | 3 |
| **Big Press** | 0 | 3 | 2 | 0 | 3 | 0 | 3 |

**Owner's review of this table (2026-11-18):** the owner went through it one move at a
time and changed two cells: Cover against Anchor is 0 (was 2), and Hot and Cold against
Hop Away is 0 (was 1). The owner said "Rest is fine". The table above has both changes.

**Signature boost** (a karma using its own signature, or the player holding the matching
Guna):

- Boosted Shedding move: sheds 2 more energy whenever it sheds any.
- Boosted Shielding move: blocks 2 more energy than the table shows.
- Boosted Shedding move against boosted Shielding move (owner, 2026-11-18: "Block
  first"): take 2 off the table number; if nothing is left, the move sheds 0 and its +2
  never applies. If something is left, add the +2. So a table 2 becomes 0, and a table 3
  becomes 3.

The reasoning behind the table, so it can be taught and not memorised:

- Jelly absorbs bumps (Push, Dash, Stomp, Big Press) but not heat, glue or a cloth.
- Hop Away escapes things on the ground (Push, Sticky) and jumps clear of Hot and Cold's
  touch (owner, 2026-11-18), but not a fast Dash, a Stomp from above or something huge.
- Rock stops shoves and bonks but cracks under Hot and Cold.
- Anchor cannot be pushed or pressed, and Cover has no effect on it because the cube
  cannot move, so it cannot wander into a wall (owner, 2026-11-18). It cannot escape glue.
- Fog cannot be targeted (Dash, Stomp, Sticky) but area moves still reach it.
- Shape-Shift slips out from under things (Stomp, Big Press, Cover) but a plain shove works.

## 4a. Every Shedding move against every Shielding move, with and without a Guna boost (current)

**Which moves can be boosted (owner, 2026-11-18):** only the moves a player gets after
defeating a karma, which are the eight special moves. Shedding: Cover, Sticky, Hot and
Cold, Big Press. Shielding: Rock, Anchor, Fog, Shape-Shift. The six basic moves (Push,
Dash, Stomp, Jelly, Hop Away, Heal) are never boosted, because no karma offers them.

The tables below use the current rules. A cell with an arrow reads "without boost →
with boost". A single number means the move cannot be boosted. The number is the energy
the other cube loses.

**The Shedding move is boosted (+2 whenever it sheds any energy).**

| Shedding ↓ / Shielding → | Jelly | Hop Away | Rock | Anchor | Fog | Shape-Shift | Heal (no shield) |
|---|---|---|---|---|---|---|---|
| **Push** (basic) | 1 | 0 | 0 | 0 | 1 | 2 | 2 |
| **Dash** (basic) | 1 | 2 | 0 | 1 | 0 | 2 | 2 |
| **Stomp** (basic) | 0 | 3 | 1 | 2 | 0 | 0 | 3 |
| **Cover** | 2 → 4 | 2 → 4 | 2 → 4 | 0 → 0 | 1 → 3 | 0 → 0 | 2 → 4 |
| **Sticky** | 2 → 4 | 0 → 0 | 1 → 3 | 2 → 4 | 0 → 0 | 1 → 3 | 2 → 4 |
| **Hot and Cold** | 3 → 5 | 0 → 0 | 3 → 5 | 2 → 4 | 2 → 4 | 1 → 3 | 3 → 5 |
| **Big Press** | 0 → 0 | 3 → 5 | 2 → 4 | 0 → 0 | 3 → 5 | 0 → 0 | 3 → 5 |

**The Shielding move is boosted (blocks 2 more).**

| Shedding ↓ / Shielding → | Jelly (basic) | Hop Away (basic) | Rock | Anchor | Fog | Shape-Shift | Heal (basic, no shield) |
|---|---|---|---|---|---|---|---|
| **Push** | 1 | 0 | 0 → 0 | 0 → 0 | 1 → 0 | 2 → 0 | 2 |
| **Dash** | 1 | 2 | 0 → 0 | 1 → 0 | 0 → 0 | 2 → 0 | 2 |
| **Stomp** | 0 | 3 | 1 → 0 | 2 → 0 | 0 → 0 | 0 → 0 | 3 |
| **Cover** | 2 | 2 | 2 → 0 | 0 → 0 | 1 → 0 | 0 → 0 | 2 |
| **Sticky** | 2 | 0 | 1 → 0 | 2 → 0 | 0 → 0 | 1 → 0 | 2 |
| **Hot and Cold** | 3 | 0 | 3 → 1 | 2 → 0 | 2 → 0 | 1 → 0 | 3 |
| **Big Press** | 0 | 3 | 2 → 0 | 0 → 0 | 3 → 1 | 0 → 0 | 3 |

What the tables show:

- A boosted Shielding move blocks 26 of its 28 pairings completely. Only Hot and Cold
  against Rock and Big Press against Fog still get through, each for 1 energy.
- A boost never helps a Shedding move that the Shielding move stops completely.
- A boosted Shedding move against no shield sheds 4 or 5 of the 6 energy in one round.

One rule covers the remaining cases: Shedding against Shedding (both cubes lose the "no
shield" energy, +2 for a boosted move) and Shielding against Shielding (nothing happens;
Heal still heals).

History of the test videos (kept for the record):

- On 2026-11-18 Claude ran 189 cases in the sample page `prototypes/move_samples/` and
  recorded the videos in `prototypes/move_samples/videos/combinations/`. They are out of
  date: they used the two old table numbers, wrongly gave a boost to the basic moves,
  gave only the player a boost, and show the old move looks and the karma wincing. The
  owner said on 2026-11-18 that they need not be re-recorded then.
- The owner asked for a check that energy loss is not one-sided. Claude read the energy
  dots from all 23,280 recorded frames: without a boost, every pairing sheds the same
  energy whichever cube uses the move.

## 5. Each karma's move set, colour, headgear and Guna (current)

Every karma has 8 moves to pick from: its signature, one move borrowed from a related
karma, and the six basic moves. In a fight it takes its signature and 3 of the other 7
at random, with at least 1 Shedding move.

| Karma | Signature | Group | Borrowed move | Guna freed | Name of the boosted move |
|---|---|---|---|---|---|
| Jnanavaraniya | Cover | Shedding | Fog | Anant Gyan | Anant Gyan |
| Darshanavaraniya | Fog | Shielding | Cover | Anant Darshan | Anant Darshan |
| Mohaniya | Sticky | Shedding | Hot and Cold | Samyaktva | Samyaktva |
| Antaraya | Rock | Shielding | Anchor | Anant Virya | Anant Virya |
| Vedaniya | Hot and Cold | Shedding | Sticky | Avyabadhatva | Avyabadhatva |
| Ayu | Anchor | Shielding | Rock | Avagahanatva | Avagahanatva |
| Nama | Shape-Shift | Shielding | Big Press | Sukshmatva | Sukshmatva |
| Gotra | Big Press | Shedding | Shape-Shift | Agurulaghutva | Agurulaghutva |

Four karmas have Shedding signatures and four have Shielding signatures.

- **Guna names:** approved ("Guna names approved", owner, 2026-11-17). The owner reported
  "Teacher check passed" on 2026-11-19. Claude's reading, not confirmed: that check
  covers the karma and Guna pairings.
- **Player link:** the Guna freed from a karma boosts the player's copy of that karma's
  signature move. Example in the owner's words: Sticky plus the Guna freed from Mohaniya.
- **Boosted move name (owner, 2026-11-22):** a boosted move takes the Guna's name, with
  the old name small underneath so the child can still find it. Boosted Cover is called
  "Anant Gyan", with "Cover" small underneath; the same for all eight.
- **Boosted move glow (owner, 2026-11-19):** a boosted move takes the Guna's glow.

Karma colours (approved by the owner on the checklist, 2026-11-22):

| Karma | Group | Colour | Why (Claude's reasoning in `DRAFTS_ROUND2.md` part 2) | Sample colour code |
|---|---|---|---|---|
| Jnanavaraniya | Ghati | Dark blue | Second dark leshya colour (Neel) | `#1f3f9a` |
| Darshanavaraniya | Ghati | Grey | Third dark leshya colour (Kapot) | `#6d717e` |
| Mohaniya | Ghati | Black | Darkest leshya colour (Krishna) | `#17171c` |
| Antaraya | Ghati | Deep violet | No fourth dark leshya; violet keeps it in the dark family | `#4b2a7a` |
| Vedaniya | Aghati | Honey amber | The honey-coated sword | `#e0a526` |
| Ayu | Aghati | Iron rust | The shackles | `#9c4a24` |
| Nama | Aghati | Bright green | The painter | `#2fbf4f` |
| Gotra | Aghati | Clay ochre | The potter | `#c27a3a` |

- Vedaniya's amber cube looked like the sample child's amber cube. The owner's answer
  (2026-11-25): "Child cannot pick amber". Amber leaves the list of cube colours a child
  can choose. Not decided: which colour replaces it in that list.
- No text was found that gives each karma a colour; the scheme is Claude's proposal,
  which the owner approved. The colour codes are the ones used in the samples and can
  be tuned.
- The dark karma cubes have a light outline and a light face so they stay visible.
- Ayu's cube colour (iron rust) and the Anchor move's rusty iron are close to each
  other. Nobody has yet checked that this reads well on screen.

Headgear and lamps (owner, 2026-11-19):

- Each karma has its own headgear. The lamp of that karma has the same headgear on its
  top, and the lamp's colour matches the karma's colour, so the child can quickly see
  the link.
- The eight headgear designs are Claude's, taken from the traditional comparisons listed
  in `IDEATION.md`: Jnanavaraniya cloth over the eyes, Darshanavaraniya gatekeeper,
  Mohaniya wine, Vedaniya honey-coated sword, Antaraya treasurer, Ayu shackles, Nama
  painter, Gotra potter. The owner reported "Teacher check passed" on 2026-11-19;
  Claude's reading, not confirmed, is that this covers the headgear comparisons. The
  drawings themselves have not been approved one by one.
- Each lamp stands at the arm of its karma and lights when that karma is defeated, so
  the lit lamps show which arms and rooms are cleared (owner, 2026-11-18; the placement
  is Claude's reading, not confirmed).

## 6. Simulation by number of moves held (current fight rules; latest run, 2026-11-18)

**Superseded on 2026-11-27 by `tools/fight_sim/`.** The simulation was rebuilt and run
again for the room table (`DECISION_LOG.md`, Phase 2, "Q26 done" and "swap search").
It reproduces the figures below, then tests each arm with its own room's moves, which
this section never did. The room table was changed on its findings (DEC-070, section
8). This section is kept as history. A model, not a playtest.

**Limit of this run:** the fight rules used are the current ones. The order in which
moves are gained is the order of the room table that was current on 2026-11-18. The
room table approved on 2026-11-22 (section 8) hands the moves out in a different order,
and the child chooses which room to visit first, so the "moves held" rows below are a
guide only. The run has not been repeated for the new table.

Run at the owner's request after the table and boost decisions of 2026-11-18. Rules used:
4 rounds, 6 energy each, blind picks with both loadouts visible, each move used once.
The karma takes its boosted signature plus 3 random moves from the six basics and its
borrowed move, with at least 1 Shedding move. Boosts apply to special moves only, block first.
2,000 fights per karma for the "best four" columns, 6,000 fights for the "any four"
columns. Simulation, not playtest.

Moves are gained in this order (start, then rooms 1 to 4 of the superseded room table): Push, Jelly, Cover, Fog,
Sticky, Hot and Cold, Stomp, Hop Away, Rock, Anchor, Dash, Shape-Shift, Big Press, Heal.

- **Best four:** the player takes the strongest four of the moves held against that karma
  and plays each round with thought. This is the ceiling.
- **Any four:** the player takes four of the moves held at random and plays them at
  random. This is close to the floor.
- **No Guna / all Gunas:** none, or all, of the special moves held are boosted. A real
  player sits between the two.

Each cell is win % / tie %. The bracket is the weakest and strongest karma.

| Moves held | Best four, no Guna | Best four, all Gunas | Any four, no Guna | Any four, all Gunas |
|---|---|---|---|---|
| 2 | 1 / 7 (0–3) | 1 / 7 (0–3) | 1 / 7 | 1 / 7 |
| 3 | 9 / 11 (0–23) | 45 / 21 (32–57) | 9 / 13 | 43 / 22 |
| 4 | 17 / 14 (0–38) | 55 / 23 (43–70) | 19 / 16 | 53 / 24 |
| 5 | 28 / 25 (6–49) | 76 / 20 (58–94) | 22 / 18 | 59 / 25 |
| 6 | 42 / 26 (11–75) | 84 / 16 (65–100) | 29 / 21 | 67 / 23 |
| 7 | 58 / 25 (37–86) | 83 / 17 (61–100) | 35 / 23 | 66 / 23 |
| 8 | 59 / 25 (39–85) | 83 / 17 (62–100) | 29 / 22 | 58 / 22 |
| 9 | 60 / 25 (36–85) | 84 / 16 (64–100) | 27 / 20 | 57 / 22 |
| 10 | 61 / 24 (39–86) | 84 / 16 (63–100) | 26 / 19 | 56 / 23 |
| 11 | 62 / 24 (45–87) | 84 / 15 (66–100) | 26 / 20 | 54 / 24 |
| 12 | 63 / 23 (46–87) | 83 / 15 (63–100) | 24 / 19 | 53 / 24 |
| 13 | 72 / 24 (51–93) | 85 / 15 (67–100) | 27 / 22 | 58 / 23 |
| 14 | 77 / 18 (62–92) | 86 / 10 (68–100) | 27 / 21 | 55 / 22 |

What this means:

- **With the two starting moves the player cannot win** (1%). A third move is needed
  before any fight is worth trying.
- **Without a Guna, a careful player passes an even chance at 7 moves** (58%), then
  stays near 60% until Big Press and Heal arrive at 13 and 14 (in the old order).
- **With Gunas the ceiling is reached early.** At 6 moves a careful player already wins
  about 84%, and more moves add almost nothing. Gunas matter far more than move count.
- **A player who picks and plays at random stays near 25–35% without Gunas** however
  many moves are held, and near 55–65% with them. More moves do not help a random
  player, because a random four from a bigger set is no better.
- **About 1 fight in 5 is a tie** in most rows.
- **Which karma is fought still matters a lot** (for example 37% to 86% at 7 moves
  without a Guna).

Assumptions the owner has not stated: Heal applies before that round's energy loss and
cannot pass 6; both cubes reaching 0 in the same round is a tie; the order in which
moves are gained (above). The "best four" was found by trial fights, so it carries a
little upward error. The "all Gunas" column at 3 to 5 moves is a ceiling the player
cannot really reach, since a Guna needs a karma to be defeated first.

### The same loadouts as the earlier simulation, with the 2026-11-18 rules

The owner asked for the results in the earlier form. 3,000 fights per karma per row,
6 energy, a careful player. The bracket is the weakest and strongest karma. "Before" is
the win figure from the superseded run at 6 energy (section 6-old).

| Player's loadout | Win | Tie | Lose | Ends by knockout | Win before |
|---|---|---|---|---|---|
| 2 moves (Push, Jelly) | 1% (0–3%) | 6% | 92% | 44% | 0% |
| 3 moves (adds Stomp) | 14% (0–30%) | 12% | 74% | 44% | 8% |
| 4 basic moves (Push, Stomp, Jelly, Heal) | 37% (6–59%) | 20% | 43% | 17% | 32% |
| 4 moves, no Guna (Stomp, Sticky, Rock, Heal) | 38% (8–61%) | 20% | 42% | 16% | not run |
| 4 moves, 1 Guna (Sticky boosted) | 64% (49–81%) | 20% | 16% | 48% | 66% |
| 4 moves, 2 Gunas (Sticky and Rock boosted) | 69% (52–81%) | 19% | 12% | 46% | 70% |
| 4 special moves, all boosted | 74% (57–91%) | 20% | 6% | 59% | 81% |
| 4 boosted Shedding moves, no Shielding move | 86% (68–100%) | 14% | 0% | 98% | 86% |

The owner confirmed (2026-11-18) that a win chance of almost 0% with the two starting
moves is as intended and as stated before.

Two things differ from the earlier run besides the table and boost rules: Heal is applied
before that round's energy loss, and both cubes reaching 0 in the same round counts as a tie
(the earlier run counted it as a loss, which is why "4 boosted Shedding moves" now shows 14%
ties and no losses).

**Everything from here to the end of section 6a is superseded history.** These sections
keep the rules, numbers and words (attack, defend, damage) of their time. Do not code
from them.

## 6-old. Simulation of the 4-move fight (superseded 2026-11-18: old table and boosts)

1,500 fights per karma per setup. 4 rounds, blind moves with both loadouts visible, karma
loadout = signature + 3 random with at least 1 attack, karma strength fixed. The player
picks the move that does best on average against the karma's remaining moves. Win figures
are the average across the eight karmas, weakest and strongest karma in brackets.
Simulation, not playtest.

| Player's loadout | Energy 10: win / tie / knockout | Energy 6: win / tie / knockout |
|---|---|---|
| 2 moves (Push, Jelly) | 0% / 5% / 6% | 0% / 5% / 44% |
| 3 moves (adds Stomp) | 8% / 12% / 6% | 8% / 12% / 44% |
| 4 basic moves | 33% (4–55%) / 22% / 0% | 32% (3–53%) / 20% / 26% |
| 4 moves, 1 Guna | 64% (32–90%) / 16% / 1% | 66% (45–88%) / 7% / 56% |
| 4 moves, 2 Gunas | 73% (44–91%) / 16% / 1% | 70% (51–91%) / 7% / 55% |
| 4 special moves, all boosted | 87% (75–97%) / 7% / 0% | 81% (64–98%) / 3% / 80% |
| 4 boosted attacks, no defend | 99% (96–100%) / 0% / 94% | 86% (69–100%) / 0% / 100% |

What this means:

- **A first win is possible after two puzzle rooms** (4 moves), at about 1 in 3. The
  4-move fight fixes the "six rooms before any win" problem of the 8-move version.
- **At 10 energy almost nothing ends in a knockout** and about 1 fight in 5 is a tie.
  Four moves cannot remove 10 energy. At 6 energy, knockouts are common and ties halve.
- **Four boosted attacks with no defend wins nearly always at 10 energy** (99%). At 6
  energy it still wins most (86%) but can be knocked out first, so defending has a use.
- **Which karma is fought first still matters** (4% to 55% with four basic moves).

## 6b. Simulation of the 8-move fight (superseded 2026-11-15: fights are now 4 moves)

1,500 fights per karma per setup. 8 rounds, blind moves, 10 energy each, karma strength
fixed, more energy wins when moves run out. "Random" picks any remaining move. "Thinking"
picks the move that does best on average against the karma's visible remaining moves; it
is a simple rule, not the best possible play. Figures are the average across the eight
karmas, with the weakest and strongest karma in brackets. Simulation, not playtest.

| Player holds | Random: wins | Thinking: wins |
|---|---|---|
| 2 moves (Push, Jelly) | 0% | 0% |
| 4 moves (adds Sticky, Rock) | 0% | 0% |
| 6 moves (adds Stomp, Heal) | 5% (0–16%) | 4% (0–14%) |
| 8 moves, no Guna | 40% (10–75%) | 42% (23–76%) |
| 8 moves, 2 Gunas | 67% (36–93%) | 73% (60–92%) |
| 8 moves, 4 Gunas | 88% (67–99%) | 93% (86–99%) |

What this means:

- **No fight is realistically winnable with fewer than 8 moves.** Every round without a
  move is a free hit for the karma. The player must clear about six puzzle rooms before
  a first win is possible, so in practice puzzle rooms come first and fights second.
- **The first Guna is the hardest to win** (about 4 in 10), and each Guna makes the next
  fight easier. This matches the owner's "weak at first, gets stronger" intent.
- **Which karma is fought first matters a lot** (10% to 76% with 8 moves and no Guna), so
  room order does set the difficulty.

## 6a. Earlier simulation (superseded: rules from before 2026-11-15, kept for the record)

A script played 1,200 fights per karma per setup, with the karma choosing moves at
random. "Sees move" is a player who always picks the best answer to the karma's shown
move (kid mode at its best). "Blind" is a player choosing at random. These are averages
across all eight karmas. They are simulation results, not playtest results.

| Player setup | Sees move: wins | Blind: wins | Ends by knockout |
|---|---|---|---|
| 6 basic moves, no Guna | 65% | 31% | Almost never |
| 8 moves (adds Sticky, Rock), no Guna | 74% | 22% | Almost never |
| Same 8 moves, both boosted by Gunas | 97% | 51% | About 1 in 3 |
| Late game, five boosted moves | 100% | 93% | Nearly always, in 2–3 rounds |

Earlier run, before the "fight length equals player's moves" rule: a player with 6 moves
against a karma using all 8 won between 0% and 35% of fights even when seeing every move.

What this means:

- **Early fights are decided on energy left, not knockout.** The end-of-moves rule in
  section 2 is therefore not optional; it decides most early fights.
- **Late fights are too easy.** With several boosted moves the karma is knocked out in
  2–3 rounds. Two fixes were tried and neither is balanced yet: giving the karma +2
  energy per Guna held made late fights too hard (26% wins), and boost +1 with +1 energy
  per Guna gave a flat 67–83% throughout.
- **Standard mode as a pure guess is harsh.** A blind player loses most early fights, so
  standard mode probably needs a partial hint (for example, showing attack or defend).

## 7. Open questions (current)

Answered since this section was first written:

- Which room grants which moves: answered 2026-11-22, see section 8.
- Whether a boosted move keeps the karma's name: answered 2026-11-22, it takes the
  Guna's name (section 5).
- Whether the karma-to-Guna pairings and names are correct: Guna names approved
  2026-11-17; "Teacher check passed" 2026-11-19.
- End-of-moves rule, starting moves, karma scaling, hidden moves, fight length, modes,
  ties, starting energy: answered 2026-11-15 (section 1).

**Update 2026-11-27 (owner, checklist gr_*):** point 1: "Use your suggestion" (fill
with the first moves held, keeping at least one Shedding move). Point 2: "Pop-up time
counts". Point 4: "No, it stays defeated". Point 5: "Yes, in its room". Point 6 is
still to do. Point 7 was settled on 2026-11-26 (side view).

Not yet stated by the owner, and needed before the fights are coded:

1. What the pre-fight pop-up uses when time runs out and there is no complete "last
   fight" line-up (see section 1).
2. Whether the time spent in the pre-fight pop-up counts on the combat clock (section 11).
3. (Settled by the owner, 2026-11-23: a defeated karma cube becomes dust.)
4. Whether a karma that has been defeated can be fought again in the same run.
5. Whether a move lost after a lost fight (standard mode) can be won back in its room.
   Claude's reading, not confirmed: yes, because the owner said a player can return to a
   quiz or puzzle as many times as they want.
6. The simulation in section 6 has not been run again for the approved room table of
   2026-11-22.
7. The fight camera and the position of the cubes (section 12). Not approved; the owner
   asked for a sample video.

## 8. Which room gives which move (current; approved by the owner 2026-11-27, DEC-070)

The owner's rule (2026-11-22), which stands: "Each puzzle and quiz rooms give those
moves which are relevant to defeat the karma rooms connected to it."

The table (owner, 2026-11-27: "Approve new table"):

| Room | Karmas of that arm (signature) | Quiz gives | Puzzle gives |
|---|---|---|---|
| 1 | Jnanavaraniya (Cover), Darshanavaraniya (Fog) | Big Press, Shape-Shift | Heal |
| 2 | Mohaniya (Sticky), Vedaniya (Hot and Cold) | Hot and Cold, Fog | Stomp, Hop Away |
| 3 | Antaraya (Rock), Ayu (Anchor) | Cover, Rock | Push |
| 4 | Nama (Shape-Shift), Gotra (Big Press) | Sticky, Anchor | Jelly, Dash |

- All 14 moves are in the four rooms, each once. A player who already holds a move gains
  nothing more from the quiz or puzzle that gives it (owner, 2026-11-16).
- The puzzles stay as they are; only the move each one gives changed: Covered Lamps
  gives Heal by either way; Rolling Sweets gives Stomp by the buttons way and Hop Away
  by the lanes way; Closing Gates gives Push; in Room 4 Quiet Pad gives Jelly and Clear
  Lane gives Dash (Room 4's two ways: DEC-055, DEC-056, 2026-11-27).
- The quiz questions and choices do not change; only the move a right answer gives.
  Claude's reading, not confirmed: in each quiz the move that stays keeps its right
  answer and the incoming move takes the right answer of the move that left. The list
  is in `PUZZLE_QUIZ_DRAFT.md` section 4.
- Why this table: the simulation in `tools/fight_sim/` (written up in
  `DECISION_LOG.md`, Phase 2: "Q26 done", "swap search", DEC-070). With the old table
  a child using an arm's own room moves almost never won in Room 2 and nearly always
  won in Room 3. The numbers are in those files and are not repeated here. They come
  from a model, not from children playing.
- Accepted with it, as told to the owner (`DECISION_LOG.md`, DEC-070): Room 3 becomes
  much harder; the approved video shows the old rewards; a child who started with Heal
  or Push gains nothing new from that puzzle.
- Weak spot, from the energy tables in section 4a and listed for this table in
  `tools/fight_sim/swap_detail_results.md` (table "C"): a karma's own signature is
  boosted, and a boosted Rock, Anchor or Shape-Shift stops most or all Shedding moves.
  With this table:
  - Room 3's own Shedding moves, Cover and Push, shed 0 against Antaraya's boosted
    Rock and against Ayu's boosted Anchor.
  - Room 4's own Shedding moves, Sticky and Dash, shed 0 against Nama's boosted
    Shape-Shift.
  - In Room 1, Big Press sheds 1 against Darshanavaraniya's boosted Fog.
  So against Antaraya, Ayu and Nama, a child with only that room's Shedding moves
  sheds energy only in the rounds when the karma does not use its signature. The old note here said the help against Ayu and
  Nama "is in timing, not in a move that breaks through"; that still describes it,
  and it now covers Antaraya too. Nobody has tested this with a child.
- The full quiz and puzzle rules are in `PUZZLE_QUIZ_DRAFT.md`.

**Replaced by DEC-070 on 2026-11-27 (history; do not build from it).** The table
approved on 2026-11-22:

| Room | Quiz gave | Puzzle gave |
|---|---|---|
| 1 | Anchor, Big Press | Push |
| 2 | Fog, Rock | Hop Away, Heal |
| 3 | Hot and Cold, Cover | Stomp |
| 4 | Shape-Shift, Sticky | Dash, Jelly |

With it: Covered Lamps gave Push by either way; Rolling Sweets gave Hop Away by the
lanes way and Heal by the buttons way; Closing Gates gave Stomp; Quiet Pad gave Dash
and Jelly. Why each move was thought to help is in `DRAFTS_ROUND3.md` part 3. The
weak spot stated then: "a boosted Anchor or Shape-Shift stops every Shedding move.
Against Ayu and Nama the help is in timing, not in a move that breaks through."

## 9. Kevalgyan (current)

- The Kevalgyan midpoint was approved by the teacher; at that point the cube glows
  (owner, 2026-11-17).
- Kevalgyan happens only if the first four karmas the child defeats in a run are
  Jnanavaraniya, Darshanavaraniya, Mohaniya and Antaraya, in any order among themselves
  (owner, 2026-11-19).
- If any other karma is among the first four defeated, that run has no Kevalgyan
  message, no Kevalgyan bonus and no glow (owner, 2026-11-19).
- Kid mode shows a hint for which four karmas to defeat first; standard mode shows none
  (owner, 2026-11-19). The kid-mode hint is a gold star on those four lamps (approved on
  the checklist, 2026-11-22), with these words on entering the hall the first time:
  "See the four lamps with a star? Free those Gunas first to reach Kevalgyan." (wording
  approved 2026-11-22).
- After Kevalgyan the cube moves 20 percent faster everywhere in the dungeon, rope
  bridges included (owner, 2026-11-19). Fights are turn based, so nothing changes inside
  a fight.
- After Kevalgyan only the bridge bonus is 50 percent larger (owner, 2026-11-19). All
  other points stay the same.

## 10. Kid mode and standard mode (current)

Every difference the owner has decided:

| | Kid mode | Standard mode |
|---|---|---|
| Language | Easier quiz language | Standard language |
| Karma names in quiz choices | None; the name is shown after a right choice | All four choices name a karma, four different names |
| Puzzles | Hints | No hints |
| Losing a fight | Costs nothing | One random move lost if 5 or more are held; never the last Shedding move |
| Rope bridge | Easy swing; very rarely makes the cube fall | Tough swing, with gusts of wind |
| Bridge bonus | 10 points | 20 points (2 times) |
| Hint for the four Kevalgyan karmas | Gold star on the four lamps | None |
| Quiz question read aloud | Yes | No |

The same in both modes: the 20 seconds to choose starting moves; the fight rules, the
moves and the energy table; a tie costs nothing. The mode is chosen at the start of
every run. The mode selection screen does not list what differs between the modes
(owner, 2026-11-21). Best score and best time are kept separately for each mode (owner,
2026-11-19).

## 11. Score and clock (current)

The owner accepted Claude's score proposal on 2026-11-19 ("I accept your score
proposal").

| Item | Points |
|---|---|
| Each karma defeated | 100 |
| Each right quiz answer | 25 |
| Each puzzle solved | 50 |
| Each rope bridge crossed on the first attempt | 10 in kid mode, 20 in standard mode |
| The same bridge bonus after Kevalgyan | 15 in kid mode, 30 in standard mode |
| Kevalgyan (only by the rule in section 9) | 200 |
| Moksha | 300 |
| Time bonus | 600 minus the combat seconds, never below 0 |

- Points are never taken away. Each item scores once per run.
- A bridge gives its bonus only if the child's first attempt at that bridge succeeds. A
  fall on the first attempt means no bonus for that bridge (owner, 2026-11-19). Claude's
  reading, not confirmed: no bonus for that bridge for the rest of that run.
- Not stated: whether a two-move puzzle scores 50 once, or 50 for each way through.
  Claude's reading, not confirmed: once per puzzle.

The clock (owner, 2026-11-17):

- "clock counts the time player takes to defeat all 8 karmas. It counts combat time."
- Time in lost and tied fights counts too (the owner accepted Claude's recommendation).
- Claude's reading, not confirmed: the clock runs only inside fights; time in the hall,
  arms, bridges, quizzes and puzzles is not counted.
- A restart begins from zero with no moves and no Gunas. The profile keeps the latest
  and the best result. A child may restart before finishing a run: the unfinished run is
  dropped, the best stays, and "latest" updates only when a run is completed.
- The end of game page shows Moksha, all eight lamps lit, the score counted up line by
  line, the combat time, and "New best score!" when it is one (approved on the
  checklist, 2026-11-22).

## 12. Where a fight happens (current)

- Each of the eight combat rooms is named after its karma (owner, 2026-11-19). A combat
  room can be entered both from the arm's bent end and across a rope bridge from the
  arm's quiz room (owner, 2026-11-19).
- On the map a combat room has a bright red dot while its karma is active and a faded
  red dot once it is defeated (owner, 2026-11-19).
- A fight moves to its own world, the combat scene of the move samples, not a view
  inside the dungeon room. The screen fades from the dungeon into the fight and fades
  back with the cube on the same spot (owner, 2026-11-19 and 2026-11-20). The map is
  hidden during a fight.
- Claude's reading, not confirmed: the fight starts when the child presses Enter on the
  red carpet in the combat room, as in the approved hand-off sample.
- **Not approved, being reworked: the fight camera and the cubes' position.** The owner
  on the checklist, 2026-11-25: "Fight is fine but not the camera and cube
  position..cube should look each other. Camera should not be corner but proper side
  view. Show sample video." So the fight rules and moves stand; the two cubes are to
  face each other and the camera is to be a proper side view, not a corner view. No
  sample of this has been approved yet.
- **Not approved, being reworked: the overall look of the gameplay video.** The owner
  chose the richer, softer, less bright look on 2026-11-23, but said of the full
  gameplay video on 2026-11-25: "Video quality and graphics was dull." Claude's reading,
  not confirmed: "dull" covers both the compressed phone copies and the dim, low-colour
  look. The look of the fight scene is open until the owner has seen a new sample.
