# Karma Dungeon — Puzzle and Quiz Draft

**Status: Updated to owner decisions up to 2026-11-25. Sections 2 to 5 were brought
up to date on 2026-11-27 for the new room table (DEC-070) and Room 4's two ways
(DEC-055, DEC-056). Old values are kept, marked replaced.**

- Section 1 (rules) and section 2 (which room gives which move) are owner decisions and
  are **current**.
- Section 3 (puzzles) is **current**: the owner approved the four puzzle samples on the
  checklist on 2026-11-22, and approved which move each one gives with
  `DRAFTS_ROUND3.md` part 3 on the Round 3 checklist the same day. The four puzzles
  stay as they are, in their rooms; only the move each one gives changed.
- Section 4 (quiz): the four questions are unchanged. The owner reported "Teacher check
  passed" on 2026-11-19 (Claude's reading, not confirmed: this covers the quiz wording).
  Which right choice gives which move was approved by the owner on the checklist on
  2026-11-25.
- Sections 5 to 7 hold the hint wording, the rooms' place in the dungeon and the open
  questions.
- The owner's own words are in `IDEATION.md`, which stays the source of truth.
- The game will be built in Godot 4 (owner, 2026-11-23), which is used to make both a
  web version and a Windows program (owner, 2026-11-25: "Go with Godot 4 and use godot
  to create both web version and exe version"). Playing from a web link with nothing to
  install: "Yes, it is a must".

**Words used here (owner, 2026-11-23):** the two move groups are **Shedding moves** (was
"attack moves") and **Shielding moves** (was "defend moves").

## 1. Rules the owner has stated (current)

Rooms:

- The dungeon has 12 rooms: 8 combat rooms and 4 quiz and puzzle rooms.
- Each quiz and puzzle room has one quiz and one puzzle, and teaches about 2 karmas.
- Room outcome is based on the choices the child makes.
- A room's quiz and puzzle give the moves that help defeat that arm's two karmas (owner,
  2026-11-22): "Each puzzle and quiz rooms give those moves which are relevant to defeat
  the karma rooms connected to it."
- All 14 moves are in the four rooms. A player who already has a move gains nothing more
  from the puzzle or quiz that gives it.
- A player can return to any quiz or puzzle as many times as they want.

Quiz:

- One question per quiz, with 4 choices:
  - two right choices, each about a different karma, each giving a move;
  - one choice with no effect, neither right nor wrong;
  - one wrong choice, which strips the player of a random move.
- Every quiz holds two moves.
- Learning the right answers by trial is intended; the cost is that a wrong choice
  strips a move.
- A wrong choice can strip any move, including the two starting moves and Guna-boosted
  moves.
- A player with no Shedding move cannot enter a combat room; the game tells them why.
- **The quiz closes after every response (owner, 2026-11-25).** "Quiz should close after
  every response of child. If it wrong it shows wrong and close with effects it has. If
  correct, it close and shows the effect it has. That is move gained or lost." So:
  - a right choice: the quiz closes and the game shows the move gained;
  - the wrong choice: the quiz shows that it is wrong, closes, and the game shows the
    move lost;
  - to answer again, the child opens the quiz again.
  This replaces the flow in the full gameplay video of 2026-11-23, where the quiz stayed
  open until both of its moves were won; the owner called that wrong.
- Karma names must not give the answer away (2026-11-18): kid mode uses no karma names
  in the choices and shows the name after a right choice; standard mode names a karma in
  all four choices, and the four names are all different. The wrong choice uses a
  fourth karma's name.
- A question must be something kids can connect with (2026-11-18). Claude's reading, not
  confirmed: the story in each question comes from a child's own everyday life.
- In kid mode the quiz is read aloud (owner, 2026-11-22: "Both"; see `SOUND_DRAFT.md`).

Puzzle:

- Some puzzles hold two moves and some hold one.
- Moves do nothing inside a puzzle room (owner, 2026-11-18: "I accept no moves inside
  puzzle room"). Every puzzle is solved by walking and bumping into things only, so a
  cube with no moves at all can solve it. The owner's reasons: every player enters with
  a different move list, and a player may hold no moves.
- Failing a puzzle carries no penalty.
- In a two-move puzzle, the second move is earned by replaying and taking the other way
  through.
- **One visit solves the puzzle one way (owner, 2026-11-25).** "After solving one
  puzzle, close puzzle room and come back to dot room. If cube to wants, it should again
  enter puzzle room to solve the puzzle in same way or the other way." This replaces the
  flow in the full gameplay video of 2026-11-23, where the puzzle room stayed open until
  both ways were solved.

Modes:

- Kid and standard mode differ in the language used. Kid mode has hints for puzzles and
  easier quiz language (owner, 2026-11-16 and 2026-11-19).

When a move is won (owner, 2026-11-21):

- If the player does not already have the move, the game shows the cube doing the move
  once, with its name and a one-line description, then a button to carry on.
- A move already owned shows no sample.

Score (owner accepted Claude's proposal, 2026-11-19): each right quiz answer 25 points,
each puzzle 50 points. Each scores once per run and points are never taken away. The
full score table is in `COMBAT_DRAFT.md` section 11.

## 2. Which room gives which move (current; approved by the owner, 2026-11-27, DEC-070)

The owner, 2026-11-27: "Approve new table". It replaces the table of 2026-11-22. Why:
`DECISION_LOG.md`, Phase 2 (fight simulation, swap search, DEC-070); the numbers are
in `tools/fight_sim/` and come from a model, not a playtest.

| Room | Karmas taught (signature move) | Quiz gives | Puzzle gives |
|---|---|---|---|
| 1 | Jnanavaraniya (Cover), Darshanavaraniya (Fog) | Big Press, Shape-Shift | Heal |
| 2 | Mohaniya (Sticky), Vedaniya (Hot and Cold) | Hot and Cold, Fog | Stomp, Hop Away |
| 3 | Antaraya (Rock), Ayu (Anchor) | Cover, Rock | Push |
| 4 | Nama (Shape-Shift), Gotra (Big Press) | Sticky, Anchor | Jelly, Dash |

Each of the 14 moves is given once.

**Replaced by DEC-070 on 2026-11-27 (history):** the table approved on the checklist
on 2026-11-22, with reasons in `DRAFTS_ROUND3.md` part 3: Room 1 Anchor, Big Press /
Push; Room 2 Fog, Rock / Hop Away, Heal; Room 3 Hot and Cold, Cover / Stomp; Room 4
Shape-Shift, Sticky / Dash, Jelly.

Superseded table (liked 2026-11-16, replaced 2026-11-22): Room 1 Cover, Fog / Push,
Jelly; Room 2 Sticky, Hot and Cold / Stomp, Hop Away; Room 3 Rock, Anchor / Dash; Room 4
Shape-Shift, Big Press / Heal.

## 3. The four puzzles (current; approved by the owner, 2026-11-22)

Decided by the owner:

- The four puzzle samples (Covered Lamps, Rolling Sweets, Closing Gates, Quiet Pad),
  "solved by walking and bumping only", were approved on the checklist on 2026-11-22.
- Which move each puzzle gives was approved on the Round 3 checklist on 2026-11-22, with
  `DRAFTS_ROUND3.md` part 3: "The four approved puzzles stay as they are; only the move
  each one gives changes".

| Room | Puzzle | Gives (DEC-070, 2026-11-27) | 2026-11-22 to 2026-11-27 it gave (replaced) | Before 2026-11-22 it gave |
|---|---|---|---|---|
| 1 | Covered Lamps | Heal, by either way | Push, by either way | Push (crates way), Jelly (lever way) |
| 2 | Rolling Sweets | Lanes way: Hop Away. Buttons way: Stomp | Lanes way: Hop Away. Buttons way: Heal | Lanes way: Hop Away. Buttons way: Stomp |
| 3 | Closing Gates | Push | Stomp | Dash |
| 4 | Quiet Pad and Clear Lane | Quiet Pad way: Jelly. Clear Lane way: Dash | Quiet Pad: Dash and Jelly | Heal |

- Room 4 has two ways since 2026-11-27 (DEC-055; sample approved, DEC-056).
- The puzzles themselves did not change with DEC-070; only the move each gives.
- **Not checked, for the owner:** the stories below were written for the old rewards.
  Where a story no longer suits its new move, it is flagged in place and nothing is
  changed.

How every puzzle works:

- The child only walks. Walking into an object bumps it.
- A puzzle never needs a move. Moves do nothing inside a puzzle room (accepted by the
  owner, 2026-11-18).
- The move is the reward at the end, as it is for a right quiz answer.
- Failing costs nothing; the room resets and the child tries again.
- When the puzzle is solved one way, the puzzle closes and the cube is back in the dot
  room. The child may enter again to solve it the same way or the other way (owner,
  2026-11-25).

### Room 1 — Covered Lamps (Heal; was Push until DEC-070)

The room is dim. Three lamps are hidden under crates on a floor of squares. The child
sees only the squares near the cube.

- **Rule the child learns:** walking into a crate slides it one square. A crate cannot
  slide into a wall or into another crate.
- **Way 1, earns Heal:** slide all three crates off their lamps. One crate is boxed in by
  another, so the child has to work out the order.
- **Way 2, also earns Heal:** leave the crates alone and find the winding path between
  them, in the dim light, to a lever at the back. The lever lifts every crate at once.
- **The choice:** move what is in the way, or find a way around it. Both ways give the
  same move, so there is nothing more to win by replaying the other way.
- **Flag for the owner:** this room gave Push until 2026-11-27. Sliding crates and
  "move what is in the way" suit Push; nothing here speaks of Heal. Not changed.

### Room 2 — Rolling Sweets (Hop Away, Stomp; the buttons way gave Heal until DEC-070)

Sweets roll out of a chute and across the room in lanes, in a steady rhythm. A cube
that touches a sweet goes back to the door it came in by.

- **One room design (owner confirmed, 2026-11-18):** the three buttons, the wall sign and
  the far door are always in the room. The child sees both ways on every visit and
  picks one.
- **Lanes way, earns Hop Away:** cross the room to the far door without touching a
  sweet. The child has to watch the rhythm of each lane and walk through the gaps.
- **Buttons way, earns Stomp:** three floor buttons close the chute, but only when
  stepped on in the right order. A row of pictures on the wall shows the order. The
  child has to read the clue and plan a route to the buttons that stays clear of the
  lanes.
- **The choice:** stop the sweets at their source, or learn to stay clear of them.
- The second move is earned by playing the room again and taking the other way.
- Note: stepping on floor buttons suits Stomp, and this way gave Stomp before
  2026-11-22. No mismatch seen.

### Room 3 — Closing Gates (Push; was Stomp until DEC-070)

Three gates stand in a row and a sand timer runs. Each gate shuts when its share of the
sand is gone. The floor between the gates has patches of soft sand that slow the cube.

- **What the child works out:** the straight path crosses the soft sand and is too slow.
  A longer-looking path on firm squares is faster. The child has to find the route that
  reaches each gate in time.
- **On a miss:** the gate shuts, the timer turns over, the gates open, and the child
  tries again.
- **Flag for the owner:** this room now gives Push. The story is about finding the
  fast path in time; nothing in it is a push. Not changed.

### Room 4 — two ways: Quiet Pad (Jelly) and Clear Lane (Dash)

Decided by the owner on 2026-11-27 (DEC-055: "I accept your suggestion and create
sample video for approval"; sample `prototypes/room4_two_ways_sample.mp4` approved on
the checklist, DEC-056).

A glowing pad sits in the middle of the room. A second pad, green with a star, is on
the far wall, and the lane to it is visible. Shapes of many forms and sizes go round
in a pack.

- **Way 1, Quiet Pad, earns Jelly only:** the solve is as approved on 2026-11-22. The
  pad fills with light only while the cube stands on it and the child presses
  nothing. Any press makes the cube look round, and the light drains. The shapes go
  round in a pack until the cube stands on the pad. Any key, button, stick move or
  mouse click counts as a press (DEC-063, 2026-11-27).
- **Way 2, Clear Lane, earns Dash:** when the shapes are away the lane is safe, and
  the child walks straight across to the far pad. A bump from a shape sends the cube
  back to the door; nothing is lost.
- The lane turns green when it is safe, in both modes (owner: "Green lane in both
  modes"). How long the lane stays open is the same in both modes (owner: "Same in
  both modes"; Claude had suggested longer in kid mode). In the sample the lane is
  safe for about 1.3 seconds every 10 seconds; numbers start from the sample and are
  tuned after the owner's own test (DEC-068).
- **The choice:** do nothing and be still, or watch, wait and go at the right
  moment. (This line is Claude's wording, not approved.)
- No single solve gives two moves (DEC-049). The second move is earned by entering
  again and taking the other way.

**Replaced (history):** until 2026-11-27 this was one puzzle, "Quiet Pad (Dash,
Jelly)", with one way through, and the text said: "Claude's reading, not confirmed,
as used in the final gameplay video: solving it once gives both Dash and Jelly." The
owner corrected that reading: "No single solve can give two moves."

Open points on the puzzles:

1. How Quiet Pad gives two moves: settled 2026-11-27 (DEC-049, DEC-055, DEC-056; above).
2. The Rolling Sweets lanes way and Closing Gates test timing as well as thinking. For
   the youngest children the kid-mode speed must be slow enough; this needs testing with
   real children.
3. Quiet Pad has very little to work out. It is meant as a calm room. (Since
   2026-11-27 the room also has the Clear Lane way.)
4. Since DEC-070: whether the stories of Covered Lamps (now Heal) and Closing Gates
   (now Push) still suit their rewards. Flagged above; not decided.

Superseded (kept as history): the first samples of 2026-11-18 each needed the move they
were meant to give and were dropped after the owner pointed this out; their videos are
in `prototypes/puzzle_samples/videos/old_dropped/`. On 2026-11-23 a helper drafted a
redesign that moved puzzles between rooms; it was dropped because the Round 3 text the
owner approved keeps the four puzzles as they are.

## 4. Quiz questions

**Status of the questions:** written by Claude and worked over with the owner on
2026-11-18. The Room 3 question is the owner's own final wording. The Room 4 classroom
story was liked by the owner. The owner reported "Teacher check passed" on 2026-11-19
(Claude's reading, not confirmed: this covers the quiz wording).

**Status of the moves in the "Result" column: changed by DEC-070 on 2026-11-27.** The
owner approved the new room table ("Approve new table"), which names the two moves of
each quiz. The questions and choices do not change; only the reward. **Which right
choice gives which of the two moves is Claude's reading, not confirmed:** the move
that stays keeps its right answer, and the incoming move takes the right answer of
the move that left. The pairing the owner approved on the checklist on 2026-11-25 is
in the last column, replaced.

| Room | Right choice about | Gives (DEC-070; pairing is Claude's reading, not confirmed) | Approved 2026-11-25 (replaced) |
|---|---|---|---|
| 1 | Jnanavaraniya | Shape-Shift | Anchor |
| 1 | Darshanavaraniya | Big Press | Big Press |
| 2 | Mohaniya | Fog | Fog |
| 2 | Vedaniya | Hot and Cold | Rock |
| 3 | Antaraya | Rock | Hot and Cold |
| 3 | Ayu | Cover | Cover |
| 4 | Nama | Anchor | Shape-Shift |
| 4 | Gotra | Sticky | Sticky |

In the question tables below, the four changed rewards read "new (was old)".

After any response the quiz closes (section 1). A right choice shows the move gained; the
wrong choice shows the move lost.

The questions use the traditional comparisons for the karmas as Claude understands them
(cloud or cloth for Jnanavaraniya, a painter for Nama, a potter for Gotra, and so on).
The wrong choice in each question carries a teaching of its own.

- **Kid mode:** no choice names a karma. After a right choice the game shows the name,
  for example "This is Jnanavaraniya karma." The question and choices are read aloud.
- **Standard mode:** all four choices name a karma, and the four names are all
  different (owner, 2026-11-18). The no-effect choice is a true statement about a third
  karma. The wrong choice pairs a fourth karma's name with a mistaken belief.

### Room 1 — Jnanavaraniya and Darshanavaraniya

Kid mode: **A cloud hides the sun. What does this show about karma?**

| Choice | Result |
|---|---|
| Karma hides what the soul knows. | Right: "This is Jnanavaraniya karma." Shape-Shift (was Anchor) |
| Karma hides what the soul sees. | Right: "This is Darshanavaraniya karma." Big Press |
| Clouds bring rain. | No effect |
| Karma destroys the soul's light forever. | Wrong: lose a random move |

Standard mode: **A cloud is in front of the sun. Which karma is like that cloud?**

| Choice | Result |
|---|---|
| Jnanavaraniya, because it covers the soul's knowledge | Right: Shape-Shift (was Anchor) |
| Darshanavaraniya, because it covers the soul's perception | Right: Big Press |
| Ayu, because it decides how long a life lasts | No effect |
| Antaraya, because it destroys the soul's knowledge forever | Wrong: lose a random move |

Teaching in the wrong choice: karma covers the soul's qualities; it never destroys them.

### Room 2 — Mohaniya and Vedaniya

Kid mode: **A cube finds a plate of sweets. What does this show about karma?**

| Choice | Result |
|---|---|
| Karma makes the cube want the sweets so much that it forgets what is right. | Right: "This is Mohaniya karma." Fog |
| Karma makes the cube feel happy now and sad later. | Right: "This is Vedaniya karma." Hot and Cold (was Rock) |
| Sweets have sugar. | No effect |
| Sweets are the cube's true happiness. | Wrong: lose a random move |

Standard mode: **A cube finds a plate of sweets. Which karma is at work?**

| Choice | Result |
|---|---|
| Mohaniya, because it makes the cube cling to the sweets and forget what is right | Right: Fog |
| Vedaniya, because it makes the cube feel pleasure now and pain later | Right: Hot and Cold (was Rock) |
| Nama, because it gives each body its form | No effect |
| Ayu, because sweets give the soul real happiness for its whole life | Wrong: lose a random move |

Teaching in the wrong choice: real happiness is the soul's own, not found in things.

### Room 3 — Antaraya and Ayu

Kid mode: **A cube is on a train ride. It wants to run and play, but it has to stay in its seat. What does this show about karma?**

| Choice | Result |
|---|---|
| Karma stops the cube from doing what it wants to do. | Right: "This is Antaraya karma." Rock (was Hot and Cold) |
| Karma keeps the soul in one body for a set time. | Right: "This is Ayu karma." Cover |
| Trains run on tracks. | No effect |
| Karma keeps the cube on the train forever. | Wrong: lose a random move |

Standard mode: **A cube is on a train ride. It wants to run and play, but it has to stay in its seat. Which karma is like this?**

| Choice | Result |
|---|---|
| Antaraya, because it blocks the cube from doing what it wants to do | Right: Rock (was Hot and Cold) |
| Ayu, because it holds the soul in one body for a fixed time | Right: Cover |
| Gotra, because it gives a high or low birth | No effect |
| Nama, because it locks the soul in one body forever | Wrong: lose a random move |

Teaching in the wrong choice: no karma lasts forever; every karma ends.

### Room 4 — Nama and Gotra

Kid mode: **In a class, every cube looks different. Each cube also comes from a different family. What does this show about karma?**

| Choice | Result |
|---|---|
| Karma gives each body its shape, like a painter. | Right: "This is Nama karma." Anchor (was Shape-Shift) |
| Karma gives each cube its family, high or low, like a potter making big and small pots. | Right: "This is Gotra karma." Sticky |
| A class has a teacher. | No effect |
| A big cube has a better soul. | Wrong: lose a random move |

Standard mode: **In a class, every cube looks different, and each cube comes from a different family. Which karma does this?**

| Choice | Result |
|---|---|
| Nama, because it gives the body its form, like a painter making many pictures | Right: Anchor (was Shape-Shift) |
| Gotra, because it gives a high or low birth, like a potter making tall and small pots | Right: Sticky |
| Mohaniya, because it makes the soul cling to things | No effect |
| Vedaniya, because a cube that feels more pleasure has a better soul | Wrong: lose a random move |

Teaching in the wrong choice: all souls are equal; only the karma differs.

## 5. Kid-mode hints (current; wording approved by the owner, 2026-11-22)

Decided by the owner: kid mode has hints for puzzles (2026-11-16, 2026-11-19). The hint
wording in `DRAFTS_ROUND2.md` part 5 was approved on the checklist on 2026-11-22, with
this rule: a hint shows in a small panel after the child has been in the room for 30
seconds without solving it, and again after each failed try.

| Room and way | Hint text (approved) | Picture hint in the room |
|---|---|---|
| 1 Covered Lamps, crates way | "Wobbly crates can slide. Try the wobbly one first." | The crate that can move first wobbles |
| 1 Covered Lamps, lever way | "Glowing squares make a path. Follow them to the lever." | The path squares glow faintly |
| 2 Rolling Sweets, buttons way | "Press the blinking button. The pictures on the wall show the order." | The next button to press blinks |
| 2 Rolling Sweets, lanes way | "Wait for a gap, then walk." | The sweets roll slower |
| 3 Closing Gates | "Bright squares are firm and fast. Sand is slow." | The firm squares are a brighter colour; the sand runs slower |
| 4 Quiet Pad | "Try letting go of the keys." | — |
| 4 Clear Lane | "Try going when the lane turns green." | The lane turns green when it is safe (in both modes) |

The Clear Lane row was added on 2026-11-27 (DEC-056). Claude's reading, not confirmed:
its hint words were approved with the owner's answer "Green lane in both modes",
since no change was asked.

The Kevalgyan hint ("See the four lamps with a star? Free those Gunas first to reach
Kevalgyan.") is in `COMBAT_DRAFT.md` section 9.

The kid-mode quiz gets no hint (owner, 2026-11-27: "No extra hint", DEC-050). The
owner's rule for the quiz is easier language, and that the quiz is read aloud.

## 6. Where the rooms are and how they open (current)

- The four quiz and puzzle rooms stand at the four dots of the swastika, one in each
  corner between two arms (owner, 2026-11-19).
- The rooms are named by corner: North-East, South-East, South-West and North-West Quiz
  Room (names approved by the owner, 2026-11-19). In the samples Room 1 is the
  North-East room, Room 2 the South-East, Room 3 the South-West and Room 4 the
  North-West, with the arms North (Room 1's karmas), East, South and West in the same
  order.
- On the map the quiz and puzzle rooms are green (owner, 2026-11-19).
- On the map a dot room's light dims in stages, one stage for each move won there, the
  way a cleared karma room dims (owner, 2026-11-25): "4 moves in a dot room should dim
  light in 4 stages and 3 moves dot room will dim the light in 3 stages." Rooms 2 and 4
  hold 4 moves; Rooms 1 and 3 hold 3. Claude's reading, not confirmed: this is for the
  map, and a move the child already holds on entering counts as won for that room.
- Each of these rooms has three rope bridges: one to each of the two combat rooms of its
  own arm, and one to the other arm that borders the same corner. There are 12 bridges
  in all (owner, 2026-11-19). On a bridge the view switches to the side view (approved
  on the checklist, 2026-11-25). The bridge rules are in `DECISIONS_SUMMARY.md`.
- The rooms have roofs, as the arms do (owner, 2026-11-19).
- **Quiz hand-off:** approved by the owner on 2026-11-20 ("I approve handoff and quiz").
  Claude's reading, not confirmed: the quiz is a panel that opens over the room after
  the child presses Enter at the quiz board; it is not a separate world.
- **Puzzle hand-off:** a puzzle moves to its own world, the puzzle scene of the samples,
  not a view inside the dungeon room (owner, 2026-11-19). The screen fades from the
  dungeon into the puzzle and fades back with the cube on the same spot (approved
  2026-11-20). Claude's reading, not confirmed: the puzzle starts when the child presses
  Enter at the puzzle corner of the room. The map is hidden while a quiz or puzzle is
  open.
- The puzzle floor is bigger than the round dot room. The owner accepted this on the
  checklist on 2026-11-25: "I am fine with it."
- The puzzle scenes use the richer, softer, less bright look the owner chose on
  2026-11-23. On 2026-11-25 the owner said of the full gameplay video: "Video quality
  and graphics was dull." The look is being reworked and is open until the owner has
  seen a new sample.

## 7. Open questions

**Update 2026-11-27 (owner, checklist gr_*):** point 1: "No single solve can give two
moves." (Claude's reading of "Yes" was wrong; which move comes first is still open.)
Point 2: "No extra hint". Point 3: "50 for each move". Point 4: "Counts as won".
Then: Room 4 has two ways (DEC-055, sample approved DEC-056). Way 1, Quiet Pad, gives
Jelly. Way 2, Clear Lane, gives Dash: a second pad on the far wall; the shapes go
round in a pack; the lane turns green when it is safe, in both modes; a bump sends the
cube back to the door and nothing is lost; the open time is the same in both modes.
Kid-mode hint: "Try going when the lane turns green."

Not yet decided by the owner:

1. How the single Quiet Pad puzzle hands out its two moves, Dash and Jelly (section 3).
   Claude's reading, not confirmed: solving it once gives both. Asked on 2026-11-23, the
   owner answered "Yes"; Claude reads that as agreeing to this, not confirmed.
2. Whether the kid-mode quiz gets a hint.
3. Whether a two-move puzzle scores 50 points once, or 50 for each move. Claude's
   reading, not confirmed: once per puzzle.
4. For the dimming of a dot room on the map: whether a move already held on entering
   counts as won for that room (Claude's reading, not confirmed: yes).
5. The new samples the owner asked for on 2026-11-25 (the quiz closing after each
   response; the puzzle closing after one way) have not yet been approved.
6. The look of the puzzle and quiz scenes ("dull", owner, 2026-11-25).

Answered:

- 2026-11-25: which right quiz choice gives which move (approved); the puzzle floor may
  be bigger than the dot room ("I am fine with it."); the quiz closes after every
  response; one visit solves a puzzle one way.

- 2026-11-18: in standard mode the wrong choice uses a fourth karma's name, so no name
  appears twice. (Claude had first read "Proceed as per your suggestion" as allowing a
  reused name; the owner corrected this.)
- 2026-11-18: the Room 3 question is the owner's choice, after several tries: "A cube is
  on a train ride. It wants to run and play, but it has to stay in its seat."
- 2026-11-19: "Teacher check passed" (the owner's report).
- 2026-11-22: the kid-mode hint wording, which room gives which move, and which move
  each of the four puzzles gives.
