# Puzzle plan for the final gameplay video

**Follows the owner-approved Round 3 table; nothing redesigned.**

Written 2026-11-23 by the `puzzles` helper, updated 2026-11-25.

`docs/DRAFTS_ROUND3.md` section 3 (approved by the owner on the checklist) says: "The four
approved puzzles stay as they are; only the move each one gives changes."

## One way per visit (owner's decision, 2026-11-25)

The owner's words: "After solving one puzzle, close puzzle room and come back to dot room.
If cube to wants, it should again enter puzzle room to solve the puzzle in same way or the
other way."

So:

- One visit to a puzzle is one way through it. When the child has solved it one way, the
  move is won, the puzzle closes, and the child is back in the dot room.
- The child may enter the puzzle again as often as they like and solve it the same way or
  the other way.
- A move the child already holds gives nothing more.
- Each clip therefore shows a single visit: fade in, one way solved, the "Move won"
  banner, fade to black. No clip plays a room twice.

## What each room's puzzle is and what it gives

| Room | Karmas | Puzzle (unchanged) | Way | Move won |
|---|---|---|---|---|
| 1 | Jnanavaraniya, Darshanavaraniya | Covered Lamps | Way 1: slide the three crates off the lamps, in the right order | Push |
| 1 | | | Way 2: leave the crates and find the winding path to the lever | Push |
| 2 | Mohaniya, Vedaniya | Rolling Sweets | Way 1, lanes: cross the room through the gaps between the sweets | Hop Away |
| 2 | | | Way 2, buttons: step on the three buttons in the order the sign shows, to close the chutes | Heal (was Stomp) |
| 3 | Antaraya, Ayu | Closing Gates | One way: reach each gate before it shuts, by the firm squares and not the soft sand | Stomp (was Dash) |
| 4 | Nama, Gotra | Quiet Pad | One way: stand on the pad and press no key until it fills with light | Dash and Jelly (was Heal) |

Every puzzle is solved by walking and bumping only. Failing costs nothing.

## How each puzzle is solved (as in the samples of 18 November)

- **Room 1, Covered Lamps.** Three lamps are hidden under crates. Walking into a crate
  slides it one square; a crate cannot slide into another crate. Way 1: one crate is
  boxed in, so the child works out the order and slides all three off. Way 2: the child
  leaves the crates alone, finds the path between the stone blocks (one dead end) to a
  lever at the back, and bumps it; the lever lifts every crate. Either way gives Push.
- **Room 2, Rolling Sweets.** Sweets roll out of three chutes and across the room in
  three lanes, in a steady rhythm. A cube that touches a sweet goes back to the door.
  The three buttons, the sign and the far door are always in the room. Way 1: watch each
  lane and walk through the gaps to the far door; gives Hop Away. Way 2: a wrong button
  pops back up; the sign shows the order; the child plans a route and waits for a gap in
  each lane; the third button closes the chutes; gives Heal.
- **Room 3, Closing Gates.** Three gates in a row and a sand timer. Each gate shuts when
  its share of the sand is gone. The straight path crosses soft sand and is too slow. The
  longer-looking path on firm squares is faster. On a miss the timer turns over and the
  child tries again. Gives Stomp.
- **Room 4, Quiet Pad.** A glowing pad in the middle of the room. Noisy shapes rush round
  it. The pad fills with light only while the cube stands on it and no key is pressed. A
  key press makes the cube look round and the light drains. Gives Dash and Jelly.

## The six clips

All in `prototypes/puzzle_samples/videos/final/`. The page is
`prototypes/puzzle_samples/index.html?p=<room>&way=<1 or 2>&held=<moves held at the start>`.
The run decides the order of visits, so the "Moves held" number at the start of a clip is
a URL parameter. The defaults are the run's numbers.

| Clip | Visit shown | Moves held at start (default) | "Move won" |
|---|---|---|---|
| `puzzle_room1_way1.mp4` | Covered Lamps by the crates, with the stuck-crate wrong try | 4 | Push. Already held, nothing new. |
| `puzzle_room1_way2.mp4` | Covered Lamps by the lever, with the dead end | 4 | Push. Already held, nothing new. |
| `puzzle_room2_way1.mp4` | Rolling Sweets by the lanes, with one touch of a sweet | 6 | Hop Away (new) |
| `puzzle_room2_way2.mp4` | Rolling Sweets by the buttons, with the wrong button | 7 | Heal (new) |
| `puzzle_room3.mp4` | Closing Gates: the slow try through the sand, then the firm path | 10 | Stomp (new) |
| `puzzle_room4.mp4` | Quiet Pad: the pad filling, one key press that drains it, the pad filling to the top | 13 | Dash (new), then Jelly. Already held, nothing new. |

`old_combined_puzzle_room1.mp4` and `old_combined_puzzle_room2.mp4` are the clips of
23 November that played both ways in one visit. They are kept only for reference.

The clips do not say on screen why a puzzle fits its move. They only state the move won.

## The look

- Each puzzle plays on a round platform in the dark gap with three rope bridges, pillars,
  paper lanterns, the gold rim and the room's tint, in the look of
  `dungeon_walkthrough/index.html?rich=1`.
- After the owner's note of 2026-11-25 ("Video quality and graphics was dull"): a soft key
  light shines on the play floor only, the puzzle pieces have stronger colours and a
  little glow of their own, and the picture has a little more colour and contrast. The gap
  round the platform is as dark as before.
- The camera sits behind and above the cube, a little to its left. The cube faces the way
  it walks and has no arms, as in the walkthrough.
- The label top left reads "Quiz and puzzle room: <the two karmas>". A "Moves held: N of
  14" box and the "Keys pressed" box are top right.
- The bigger puzzle platform stays (owner, 2026-11-25: "I am fine with it.").

## Claude's reading, not confirmed

1. **Room 4 gives two moves from one solve.** The approved text says Quiet Pad "gives Dash
   and Jelly" but not how. The clip shows the pad solved once and awards both: "Move won:
   Dash" (new) and "Move won: Jelly. Already held, nothing new." The owner was asked and
   answered "Yes"; this is still recorded here as Claude's reading until it is written
   into the design documents.
