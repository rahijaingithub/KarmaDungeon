# Karma Dungeon — drafts for approval, round 5

**Status (2026-11-28): answered by the owner the same day.** 38 of the 39 items on
the checklist were answered (DEC-093 to DEC-104); one was not. The table below
gives the answer to each item. The drafts further down are left as they were
written; where a draft says "Claude's proposal, not approved", the table says
what the owner decided. The owner's words are in `IDEATION.md`, 2026-11-28.

| id | Status | The owner's answer |
|---|---|---|
| `r5_words_keval` | approved | "Approved" |
| `r5_q_kevalwords` | **changed** | "Change it, see note": "Absolute Knowledge " (in place of "Perfect knowledge") |
| `r5_words_noshed` | approved | "Approved" |
| `r5_words_howto` | approved | "Approved" |
| `r5_words_moves` | approved | "Approved" |
| `r5_q_sheds` | **changed** | 'Write "Sheds up to 2 energy"' (Claude's reading, not confirmed: also "Sheds up to 3 energy") |
| `r5_words_fight` | approved | "Approved" |
| `r5_words_quiz` | approved | "Approved" |
| `r5_q_teachline` | approved | "Yes, show it" |
| `r5_words_small` | approved | "Approved" |
| `r5_q_kidwords` | approved | "No, one wording for both" |
| `r5_guna_look` | approved | "Approved" |
| `r5_q_gunashape` | approved | "A small light" |
| `r5_q_gunacolour` | approved | "Its karma's colour" |
| `r5_playtest_passfail` | approved | "Approved" |
| `r5_q_passmark` | **changed** (not the suggestion) | "No number, I judge by watching" |
| `r5_q_whojudges` | approved | "The owner" |
| `r5_q_onfail` | **changed** (not the suggestion) | "I decide on the day" |
| `r5_q_startpoints` | approved | "Yes, once" |
| `r5_q_comeback` | **changed** (not the suggestion) | Not answered in round 5. Answered later the same day (fin_comeback, DEC-105): "Nothing in either mode" |
| `r5_q_leftclock` | approved | "Yes, up to the last finished round" |
| `r5_q_popupleave` | approved | "No, nothing is lost" |
| `r5_q_removedfame` | **changed** (not the suggestion) | "No, it stays" |
| `r5_q_continueplace` | approved | "Where it last saved" |
| `r5_q_nameletters` | approved | "A to Z, 0 to 9 and space" |
| `r5_q_settingsfor` | approved | "For the computer" |
| `r5_q_tunes` | approved | "Use your suggestion" |
| `r5_q_sounds6` | approved | "Approve all six" |
| `r5_q_lanesound` | approved | "Use your suggestion" |
| `r5_q_speechlater` | approved | "Leave until speech is added" |
| `r5_q_quizwords` | approved | "Approve as written" |
| `r5_q_twoversions` | approved | "Accept, show nothing" |
| `r5_q_websilent` | approved | "Accept the silence" |
| `r5_q_exewhere` | **changed** (not the suggestion) | "Both" |

Five more items of the same round were about the technical design and are not
drafted in this file: r5_macdone ("Use your suggestion"), r5_secondpc ("This PC
only, risk accepted"), r5_escclock ("Clock stops while the box is open"),
r5_twopoints ("Approved"), r5_techdesign ("Approved").

Later the same day, checklist section "Last points before building" (DEC-105 to
DEC-110), touching these drafts: on a boosted move the "Sheds up to 2 energy" line
"stays the same" (1.4); teaching lines are shown with "Capital and full stop"
(1.6); the line "You left the fight. It counts as lost." (1.7) is not shown,
because coming back shows "Nothing in either mode"; a removed child's name "stays
taken" (part 4).

Each part below has a short id (r5_...). The full list is at the end.

Why this round: the build list (`REQUIREMENTS.md`, Part 4) still has gaps that are
Claude's to draft and the owner's to approve. They block the Requirements Gate.

How the drafts were made:

- Where the owner already approved words, those words are used and the place is
  named. They are not reworded.
- Many words below come from the sample pages that made the approved video
  (`prototypes/dungeon_walkthrough/index.html`, `prototypes/move_samples/index.html`,
  `prototypes/final_gameplay/full_block.js`, `prototypes/start_screens/index.html`).
  **Claude read the sample pages, not the video itself.** Such lines are marked
  "(sample)".
- Lines marked "(new)" are Claude's own and have never been shown to the owner.
- No Jain fact, number or rule is added. Where one is needed, it is asked as a
  question, with a suggested answer first.
- The players are 5 to 10 years old. The lines are short, for a 7 year old to read.

---

## 1. Missing words on screen (gap G-09)

**Claude's proposal, not approved.** Seven groups. One tick approves a group.

### 1.1 Kevalgyan message — `r5_words_keval`

Shown once, when the fourth karma falls and the first four are the right four
(REQ-KEV-01).

> **Kevalgyan** (sample)
> Perfect knowledge (sample)
> +200 points. Your cube glows and moves faster. (new)

- "+200", the glow and the faster cube are decided (Summary §13, §15).
- **Question `r5_q_kevalwords`:** the sample shows "Perfect knowledge" under the
  word Kevalgyan. Is that the right short meaning for children? Claude cannot judge
  this. Suggested: keep it, as shown in the approved video.

### 1.2 No Shedding move — `r5_words_noshed`

Shown at a combat room when the child holds no Shedding move. The owner's rule
(2026-11-16): the game "tells player that they do not have attack move to enter
combat room."

> You have no Shedding move. (new)
> Win one in a quiz or puzzle room. Then come back. (new)

### 1.3 How to play — `r5_words_howto`

One page, opened from the title page.

> **Goal** (sample)
> Defeat the eight karmas, free the eight Gunas, attain Moksha and rise to
> Siddhashila. (sample)
>
> **Moves** (new heading)
> Win the quiz and the puzzle rooms to earn moves. Defeat a karma to free its
> Guna. (sample)
>
> **Fights** (new heading)
> A fight has 4 rounds. Pick one move each round. (new)
> You can use each move once. (new)
> Red is a Shedding move. Green is a Shielding move. (sample)
>
> **Keyboard and mouse** (sample)
> Move: arrow keys or W A S D. Run: hold Shift.
> Choose: Enter, Space or click. Go back: Esc.
> Big map: M.
>
> **Controller** (sample)
> Move: left stick. Run: hold the right trigger.
> Choose: A. Go back: B. Big map: Back.
>
> The game also works with the sound off. (sample)

- The controls are the approved ones (Summary §2, checklist 2026-11-22).
- The fight lines repeat decided rules only (Summary §10).

### 1.4 One line for each of the 14 moves — `r5_words_moves`

Shown on the "New move" card and on the starting moves screen. These are the lines
in the sample that made the approved video, except Cover.

| Move | Line |
|---|---|
| Push | Slides in and shoves. Sheds 2 energy. (sample) |
| Dash | Quick zoom and bonk. Sheds 2 energy. (sample) |
| Stomp | Hops high and lands with a boing. Sheds 3 energy. (sample) |
| Cover | Throws a cloth over the other cube. Sheds 2 energy. (changed, see below) |
| Sticky | Glues itself on and will not let go. Sheds 2 energy. (sample) |
| Hot and Cold | One touch, red hot then icy cold. Sheds 3 energy. (sample) |
| Big Press | Grows huge and leans down. Sheds 3 energy. (sample) |
| Jelly | Goes wobbly and absorbs bumps. (sample) |
| Hop Away | Jumps clear. (sample) |
| Heal | Rests and glows. Restores 3 energy. (sample) |
| Rock | Turns to solid stone. Shoves and bonks cannot move it. (sample) |
| Anchor | Turns to heavy rusty iron. Too heavy to move. (sample) |
| Fog | Hides in a puff of mist. (sample) |
| Shape-Shift | Flattens or stretches out of the way. (sample) |

- Cover in the sample reads "Throws a dim blanket over the karma." The owner's own
  words for the look are "cover is thrown and cube move around haphazardly"
  (2026-11-18), so "cloth" and "the other cube" are used here.
- **Question `r5_q_sheds`:** "Sheds 2 energy" is the number when the other cube has
  no shield. Against a shield it can be less (Combat §4). Keep the short line as in
  the video (suggested), or write "Sheds up to 2 energy"?

### 1.5 Fight captions, and the tie — `r5_words_fight`

One short line under the fight, changing as the fight goes.

| When | Line |
|---|---|
| The fight opens | Jnanavaraniya karma. Its signature move is Cover. (sample; the name and move change) |
| Before round 1 | Each side takes four moves into the fight. (sample) |
| Each round | Round 1 of 4. Both sides choose a move. (sample) |
| Moves are shown | You: Push. Karma: Fog, its signature move. (sample) |
| The child's move is boosted | You: Anant Gyan, with Guna boost. (sample wording "with Guna boost") |
| A cube loses energy | The karma cube loses 2 energy. / You lose 2 energy. (new; the number changes) |
| A shield stops it all | Blocked! No energy lost. (new) |
| Both moves boosted | Both moves are boosted. The shield blocks first. (sample) |
| The child has no move left | You have no move left. The karma still plays. (new; rule DEC-057) |
| Moves run out, child ahead | You have more energy. You win! (new; rule "More energy wins") |
| The child wins | Karma defeated. Guna freed: Anant Gyan (sample; the name changes) |
| The child loses, kid mode | Lost. In kid mode nothing is taken. Try again. (sample) |
| The child loses, standard mode, a move is taken | Lost. One move is taken. Try again. (new) |
| The child loses, standard mode, no move is taken | Lost. Try again. (new) |

The tie (owner, 2026-11-15: "either restart the match or exit room."):

> A tie! Nobody wins. (new)
> Buttons: **Try again** / **Leave the room** (new)

- The words attack, defend, damage, hit, hurt, beat and kill are not used
  (Claude's working rule in Combat, not approved).

### 1.6 Quiz results — `r5_words_quiz`

The quiz closes after every answer and shows what happened (owner, 2026-11-25).

| Answer | Words |
|---|---|
| Right, kid mode | Right! This is Jnanavaraniya karma. (sample; "This is Jnanavaraniya karma." is approved, Puzzle §4) |
| Right, standard mode | Right! (new; the choice already names the karma) |
| Right, first time | +25 points (sample) |
| Right, again | Points for an answer are given only once. (sample) |
| Right, move already held | You already have this move. (new) |
| No effect | Nothing happens. This choice is neither right nor wrong. (sample) |
| Wrong | Wrong. This choice takes away a move. (sample) |
| Wrong, no move to take | Wrong. You have no move to lose. (new) |
| Card after a wrong answer | Move lost (sample), with the move's name |
| Card after a new move | New move! (sample) |

- **Question `r5_q_teachline`:** each wrong choice carries a teaching line in
  Puzzle §4, for example "karma covers the soul's qualities; it never destroys
  them". Should that line show on screen after a wrong answer? Suggested: yes, the
  line written in Puzzle §4 for that room, one line, both modes.

### 1.7 "Stop for now?", names and small messages — `r5_words_small`

The "Stop for now?" box (name fixed by the owner, DEC-065):

> **Stop for now?**
> Your game is saved. You can carry on next time. (new)
> Buttons: **Stop** / **Keep playing** (new)

Inside a fight in standard mode, one more line, fixed by the owner (2026-11-28,
checklist n2_esc; DEC-086):

> This fight will count as lost.

In kid mode there is no warning and nothing is lost (same decision).

Names (rule DEC-064: up to 12 letters, no two the same on one computer):

> That name is taken. Try another. (new)
> Type a name first. (new; for an empty name)

Other small messages:

| When | Words |
|---|---|
| Restart, before it happens | Start again from zero? Your best score stays. (new; rule Summary §15) Buttons: **Start again** / **No** |
| A puzzle way whose move is already held | You already have this move. (new) |
| Coming back to a fight that was left, standard mode | You left the fight. It counts as lost. (new; see question `r5_q_comeback`) |

- **Question `r5_q_kidwords` (gap G-10):** the owner said the modes "differ in the
  language used" (2026-11-15). Only the quiz has two wordings. Should any other
  text have an easier kid-mode version? Suggested: no. All the lines above are
  written once, simple enough for both modes; only the quiz differs.

---

## 2. The look of each Guna (gap G-13)

**Claude's proposal, not approved.** `r5_guna_look`

What is already decided:

- Gunas do not fight; a freed Guna becomes the child's companion (2026-11-15).
- "Boosted move takes guna glow" (owner, 2026-11-19).
- On the approved goal screen "the eight Guna lights circle the cube and merge
  into it" (`DRAFTS_ROUND3.md` part 2, approved 2026-11-22).
- The eight karma colours (approved 2026-11-22).
- In the sample that made the approved video, a freed Guna is a small glowing ball
  in **its karma's colour**, with a pale shell and a soft halo, and it follows the
  cube. (Read from `prototypes/final_gameplay/full_block.js`: "a freed Guna, in its
  karma's colour, follows the child". Not checked against the video itself.)
- The owner's first words (2026-11-15) spoke of "cute Cubes as characters (player,
  bad karma and good karma)". The approved video shows lights, not cubes.

Proposal: keep what the approved video shows.

| Guna | Freed from | Light colour (its karma's approved colour) | Halo |
|---|---|---|---|
| Anant Gyan | Jnanavaraniya | Dark blue | Pale, so it can be seen |
| Anant Darshan | Darshanavaraniya | Grey | Pale, so it can be seen |
| Samyaktva | Mohaniya | Black | Pale, so it can be seen |
| Anant Virya | Antaraya | Deep violet | Pale, so it can be seen |
| Avyabadhatva | Vedaniya | Honey amber | Same colour |
| Avagahanatva | Ayu | Iron rust | Same colour |
| Sukshmatva | Nama | Bright green | Same colour |
| Agurulaghutva | Gotra | Clay ochre | Same colour |

- **Already decided:** the eight colours themselves; that a Guna follows the cube;
  that a boosted move glows.
- **New here:** saying as a rule that a Guna's light and the glow of its boosted
  move use its karma's colour; the pale halo for the four dark ones.
- The glow of a boosted move: the same colour as that Guna's light.

Two questions, because Claude should not settle them alone:

- **`r5_q_gunashape`:** a Guna is a small glowing light, as in the approved video
  (suggested), or a small cute cube, as first said on 2026-11-15?
- **`r5_q_gunacolour`:** a Guna shines in its karma's colour, as in the approved
  video (suggested). This means Samyaktva is shown as a black light with a pale
  halo, and Anant Gyan as dark blue. Is it right to show a Guna in its karma's
  colour? The other ways: one soft gold-white light for all eight, or a set of
  eight light colours of their own. Claude has no Jain source for any of these.

---

## 3. Playtest with children: pass and fail (TASKS R4)

**Claude's proposal, not approved.** `r5_playtest_passfail`

Built only from what is agreed:

- The three stop reasons (approved 2026-11-22; checked "at the playtest with
  children", DEC-028): teachers find the teaching cannot be shown truly in this
  form; test children find the fights confusing; the team cannot keep the game
  working after release.
- Risk R-02, "too much for a 5 year old": "Accept the risk, check at the playtest"
  (DEC-025).
- The release Definition of Done, item 9: the playtest checklist is passed,
  including play by children aged 5 to 10.
- Bug levels (charter section 8): Critical and High stop a release.
- No learning check in the first version (DEC-024). So nothing below tests what a
  child has learned.
- The playtest comes after the owner's own successful test (DEC-032). No number of
  children, place or date is set, and none is proposed here.

Each line is watched by an adult. The children are not asked test questions.

| # | What is watched | Pass | Fail |
|---|---|---|---|
| 1 | Fights are not confusing | After being shown once, a child picks moves in a fight by themself and can say which cube won | A child cannot pick a move without an adult choosing it, or cannot tell who won |
| 2 | Not too much for the youngest (R-02), kid mode | A 5 or 6 year old, after being shown once, walks the dungeon, crosses a rope bridge, wins a move in a quiz or puzzle room and plays one fight to its end, win or lose | The child cannot do one of these even with the kid-mode hints |
| 3 | Soft, never scary (north star) | No child is frightened or upset by what the game shows | Any child is frightened by a karma cube, a fight, a fall or a sound |
| 4 | The teaching is shown truly | The adult watching sees nothing on screen that says something wrong about Jain teaching | Anything on screen teaches something wrong (a Critical bug, charter section 8) |
| 5 | The game keeps working | No Critical or High bug is seen; a child's saved run is still there after the game is closed and opened | Any Critical or High bug |

Not in the table: the third stop reason, "the team cannot keep the game working
after release", cannot be seen at a playtest. Line 5 is the nearest check.

Questions:

- **`r5_q_passmark`:** lines 1 and 2 need a pass mark. How many of the children
  must pass? Suggested: more than half of the children who play. Other choices:
  every child but one; or no number, the owner judges by watching.
- **`r5_q_whojudges`:** who is the adult who judges line 4? Suggested: the owner.
  (A teacher or elder seeing the fights first was answered "No need", DEC-039.)
- **`r5_q_onfail`:** what happens after a fail? Suggested: fix it and play again
  with children; the release waits. Other choices: stop the project; or the owner
  decides on the day.

---

## 4. Other open points: one question each

**Claude's proposals, not approved.** The suggested answer is first.

### Game rules

- **`r5_q_startpoints` (gap G-23).** A starting move is never "won", so it gives no
  points in its room ("Each move scores once", DEC-058). All six starting moves
  are puzzle moves worth 50, so every child gives up the same 100 points. One case
  is left: a child **loses** a starting move and then wins it in its room. Does it
  score 50 then?
  - Yes, once: it is the first time that move is won (suggested).
  - No: a starting move never scores.
- **`r5_q_comeback` (G-24, S3a).** A child closed the game inside a fight and comes
  back. What do they see?
  - Standard mode: one line, "You left the fight. It counts as lost.", then the
    "Move lost" card if a move was taken. Kid mode: nothing (suggested).
  - Nothing in either mode.
- **`r5_q_leftclock` (G-24, S3b).** Does the time of a fight that was left count on
  the combat clock?
  - Yes, up to the last round that was finished; the game saves the clock after
    each round (suggested). Time in lost fights counts already (REQ-SCORE-09).
  - No, the time of a left fight is not counted.
- **`r5_q_popupleave` (G-24, S3d).** The child closes the game while choosing 4
  moves in the pop-up, before the fight starts. Does that count as leaving the
  fight?
  - No. The fight had not started; nothing is lost (suggested).
  - Yes, in standard mode it counts as lost.
- **`r5_q_removedfame` (S1).** A player is removed. Does their place in the Hall of
  Fame go too?
  - Yes, it goes (suggested).
  - No, the name and score stay.
- **`r5_q_continueplace` (S2).** On "Continue", where does the cube stand?
  - Where it stood at the last save (suggested).
  - Always in the Central Hall.

### Names and settings

- **`r5_q_nameletters` (S4).** Which characters may a name hold, and what is on the
  letter board?
  - Letters A to Z, numbers 0 to 9 and a space (suggested).
  - Letters A to Z and a space only.
  - See note.
- **`r5_q_settingsfor` (S5).** Are the sound settings and full screen kept once for
  the computer, or for each child?
  - Once for the computer (suggested).
  - For each child.

### Sound

- **`r5_q_tunes` (gap G-11).** When does each karma's short tune play? (Tunes are
  music, not speech; speech is not in the first version.)
  - When the cube enters that karma's combat room, and once more, slower and
    brighter, when its lamp lights (suggested; this is the proposal in Sound §4).
  - Only when the fight starts.
  - See note.
- **`r5_q_sounds6` (gap G-11).** Six sounds were proposed for screens decided after
  the sound list (Sound §5): the new-move screen, the pre-fight pop-up, holding to
  remove a player, the big map, each goal on the goal screen, the Hall of Fame
  entry. Approve all six (suggested), or see note.
- **`r5_q_lanesound` (gap G-11).** Clear Lane has no sound in the list.
  - One new soft chime when the lane turns green; the far pad uses the "puzzle
    solved" sound; a bump uses the "room resets" sound (suggested).
  - No new sound; use only the sounds already listed.
- **`r5_q_speechlater` (gap G-11).** Speech is not in the first version. The
  language, the accent and who records the lines are still unknown.
  - Leave all three until speech is added (suggested).
  - See note, if the owner already knows.

### Approval

- **`r5_q_quizwords` (gap G-17).** The Room 3 question is the owner's own and the
  Room 4 story was liked. The Room 1 and Room 2 questions, and all the answer
  choices in both modes, have no tick of their own. They are in Puzzle §4.
  - Approve the questions and choices as written in Puzzle §4 (suggested).
  - Needs changes, see note.

### Versions

- **`r5_q_twoversions` (gap G-18).** On one computer the web link and the exe each
  keep their own characters. A child made in one is not in the other. (That a
  browser can lose saved data is already accepted.)
  - Accept; nothing is shown about it (suggested).
  - Accept, and add one line to "How to play": "Your cube is saved on this
    computer, in this version of the game."
- **`r5_q_websilent` (S6).** In a browser the title page is silent until the first
  click or key press.
  - Accept the silence; the title page stays as approved (suggested).
  - Add a "Click to start" screen before the title page.
- **`r5_q_exewhere` (S7).** Where do people get the Windows exe?
  - A download on the game's GitHub page (suggested).
  - Handed over on a USB stick.
  - Both.

Not asked again, settled on 2026-11-28: the Godot version, Esc in a fight, a power
cut in a fight, loading time, no picture setting, newer rules win over the video,
checks written step by step, the Mac download ships untested, the browser-saving
risk, no speech in the first version, the Hall of Fame on each computer.

---

## 5. The list for the checklist

Suggested choice first.

| id | Title | One line | Choices |
|---|---|---|---|
| `r5_words_keval` | Kevalgyan message | "Kevalgyan / Perfect knowledge / +200 points. Your cube glows and moves faster." | Approved; Needs changes |
| `r5_q_kevalwords` | "Perfect knowledge" | Is this the right short meaning of Kevalgyan for children? | Keep it; Change it, see note; Show no meaning |
| `r5_words_noshed` | No Shedding move | "You have no Shedding move. Win one in a quiz or puzzle room. Then come back." | Approved; Needs changes |
| `r5_words_howto` | How to play page | Goal, moves, fights, keyboard and mouse, controller | Approved; Needs changes |
| `r5_words_moves` | One line for each of the 14 moves | The lines of the approved video, with Cover changed to "cloth" | Approved; Needs changes |
| `r5_q_sheds` | "Sheds 2 energy" | The number is for no shield; a shield can make it less | Keep as in the video; Write "Sheds up to 2 energy" |
| `r5_words_fight` | Fight captions and the tie | One short line each round; tie: "A tie! Nobody wins." Try again / Leave the room | Approved; Needs changes |
| `r5_words_quiz` | Quiz results | Right, no effect, wrong, "Move lost", "New move!" | Approved; Needs changes |
| `r5_q_teachline` | Teaching line after a wrong answer | Show the room's teaching line from the quiz draft | Yes, show it; No |
| `r5_words_small` | "Stop for now?", names, small messages | Box words and buttons, "This fight will count as lost.", name taken, restart | Approved; Needs changes |
| `r5_q_kidwords` | Kid-mode wording outside the quiz | Does any other text get an easier kid-mode version? | No, one wording for both; Yes, see note |
| `r5_guna_look` | The look of each Guna | A small glowing light in its karma's colour; pale halo for the four dark ones | Approved; Needs changes |
| `r5_q_gunashape` | Guna: light or cube | The video shows lights; the first idea was cubes | A small light; A small cube |
| `r5_q_gunacolour` | Guna colour | Is it right to show a Guna in its karma's colour? | Its karma's colour; One gold-white light for all; Eight colours of their own, see note |
| `r5_playtest_passfail` | Playtest pass and fail | Five things watched, each with a pass and a fail | Approved; Needs changes |
| `r5_q_passmark` | Playtest pass mark | How many children must pass lines 1 and 2 | More than half; Every child but one; No number, I judge by watching |
| `r5_q_whojudges` | Who judges the teaching | The adult who checks nothing wrong is taught | The owner; A teacher, see note |
| `r5_q_onfail` | After a fail | What happens when a line fails | Fix and play again with children; Stop the project; I decide on the day |
| `r5_q_startpoints` | A lost starting move won back | Does it score 50 the first time it is won in its room? | Yes, once; No, never |
| `r5_q_comeback` | Coming back after leaving a fight | What the child sees | One line and the "Move lost" card in standard mode, nothing in kid mode; Nothing in either mode |
| `r5_q_leftclock` | Clock of a fight that was left | Does its time count? | Yes, up to the last finished round; No |
| `r5_q_popupleave` | Leaving during the choose-4 pop-up | Does it count as leaving the fight? | No, nothing is lost; Yes, lost in standard mode |
| `r5_q_removedfame` | Removed player and the Hall of Fame | Does their place go too? | Yes, it goes; No, it stays |
| `r5_q_continueplace` | Where "Continue" puts the cube | Last save place or the Central Hall | Where it last saved; Central Hall |
| `r5_q_nameletters` | Letters in a name | What the letter board holds | A to Z, 0 to 9 and space; A to Z and space; See note |
| `r5_q_settingsfor` | Sound and full screen settings | Kept for the computer or for each child | For the computer; For each child |
| `r5_q_tunes` | When a karma tune plays | The moment each karma's short tune is heard | Entering its room, and again when its lamp lights; Only when the fight starts; See note |
| `r5_q_sounds6` | Six extra sounds | The sounds proposed in the sound draft, part 5 | Approve all six; See note |
| `r5_q_lanesound` | Sound for Clear Lane | The new Room 4 way has no sound listed | One new chime plus two listed sounds; No new sound |
| `r5_q_speechlater` | Speech details | Language, accent and who records, for later | Leave until speech is added; See note |
| `r5_q_quizwords` | Quiz wording | Room 1 and 2 questions and all answer choices | Approve as written; Needs changes, see note |
| `r5_q_twoversions` | Web link and exe on one computer | Each keeps its own characters | Accept, show nothing; Accept, add one line to How to play |
| `r5_q_websilent` | Silent title page in a browser | Silent until the first click or key | Accept the silence; Add a "Click to start" screen |
| `r5_q_exewhere` | Where the Windows exe comes from | How people get the exe | Download on the GitHub page; USB stick; Both |
