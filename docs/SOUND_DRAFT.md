# Karma Dungeon — Sound and Music Draft

**Status: Updated to owner decisions up to 2026-11-25.**

- The owner approved the sound and music list (12 music tracks and 79 sounds, and where
  each plays) on the approval checklist on 2026-11-22. That list is sections 2 and 3.
- On the same checklist the owner answered three questions: spoken words "Both", music
  "Real instruments", each karma has its own short tune "Yes". Section 4 adds the files
  these answers need. The answers are decisions; the file names and the exact moments
  in section 4 are Claude's proposal, not approved.
- Section 5 lists sounds for screens the owner decided on after the list was written.
  They are Claude's proposal, not approved.
- All files exist, made by our own scripts (2026-12-05; the music again on 2026-12-26,
  DEC-120). The owner said on 2026-11-19 that the files can be added later.
- The game will be built in Godot 4 (owner, 2026-11-23), which is used to make both a
  web version and a Windows program (owner, 2026-11-25: "Go with Godot 4 and use godot
  to create both web version and exe version"). Playing from a web link with nothing to
  install: "Yes, it is a must".

**Words used here (owner, 2026-11-23):** the two move groups are **Shedding moves** (was
"attack moves") and **Shielding moves** (was "defend moves"). File names have not
changed.

This document lists every piece of music and every sound, where each one plays, and the
file name the game will look for.

## 1. Rules for all audio

Decided by the owner:

- **Real instruments** for the music, not computer instruments (2026-11-22).
- **Spoken words: "Both"** (2026-11-22): the karma names are spoken, and the quiz is
  read aloud in kid mode.
- **Each karma has its own short tune**, as well as its own sound (2026-11-22).
- **Settings holds music and the other sound choices.** The title page has a "Settings"
  option in place of a separate music or sound option (2026-11-21). Full screen is a
  check box on the title page itself, not in Settings (2026-11-22).
- The audio files are added later; the design comes first (2026-11-19).

Approved with the list on 2026-11-22 (written by Claude):

- **Gentle for young children.** No scary or harsh sounds. Karma cubes sound cheeky, not
  frightening. A fall, a lost fight and a wrong answer sound soft and a little funny.
  (The players are 5 to 10 years old: decided by the owner, 2026-11-23.)
- **Indian instruments as the common thread:** bansuri flute, santoor, tabla, tanpura
  drone, small temple bells. With the owner's answer above, these are to be real
  recorded instruments.
- **The game must work with any file missing.** If a file is not there, that sound is
  simply silent. This lets files be added one at a time.
- **Two volume sliders and a mute button,** inside Settings: one slider for music, one
  for sounds.
- **No sound carries meaning on its own.** Everything a sound tells the child is also
  shown on screen, so the game is playable with the sound off. This holds for speech
  too: every spoken word is also written on screen.
- **Format:** `.ogg` files. Music loops without a gap. Folder: `assets/audio/music` and
  `assets/audio/sfx`.

Following from the owner's decision of 2026-11-23 that a karma cube does not wince when
it loses energy (its karma falls away like dust): Claude's reading, not confirmed, is
that no karma sound should be a cry of pain.

## 2. Music (approved list, 2026-11-22)

| File | Where it plays | Mood |
|---|---|---|
| `music_title.ogg` | Title page (over the swastika dungeon animation), profile and mode screens | Warm, welcoming, slow |
| `music_hall.ogg` | Central Hall | Calm and safe, tanpura drone with soft bells |
| `music_arm_north.ogg` | North Arm (Jnanavaraniya, Darshanavaraniya) | Curious, a little misty |
| `music_arm_east.ogg` | East Arm (Mohaniya, Vedaniya) | Playful, slightly wobbly |
| `music_arm_south.ogg` | South Arm (Antaraya, Ayu) | Steady, heavy footed |
| `music_arm_west.ogg` | West Arm (Nama, Gotra) | Light, changing shape |
| `music_quiz.ogg` | Quiz view | Quiet thinking music, no beat |
| `music_puzzle.ogg` | Puzzle view | Light and patient, soft tabla |
| `music_combat.ogg` | Fight view | Lively and bouncy, never tense |
| `music_kevalgyan.ogg` | Layer added to every track after Kevalgyan | Bright, shimmering santoor |
| `music_ending.ogg` | The ending, from the Gunas merging to the soul resting at Siddhashila | Rising, peaceful, then still |
| `music_result.ogg` | End of game page and Hall of Fame page | Short and happy |

Two songs, sung by the owner (owner, 2026-12-30: "Yes, add both" and
"I think title page could be in loop."; DEC-121):

| File | Where it plays | What it is |
|---|---|---|
| `music_song_title.ogg` | Title page, player pages and mode page, round and round; `music_title.ogg` plays on How to Play, the starting moves and the goals | "Moksh ke premi" with an Indian band (rap number 10) |
| `music_song_win.ogg` | End of game page, once; then `music_result.ogg` | "Moksh ke premi", clean voice, short (rap number 9) |

Notes:

- The four arm tracks can be one tune played on four different lead instruments. That
  keeps the cost low and helps the child tell the arms apart by ear.
- On a rope bridge the arm music drops low so the creak and the wind can be heard.
- After Kevalgyan the same music carries on with the bright layer on top. The dungeon
  should feel lighter, not different. Kevalgyan happens only in a run where the first
  four karmas defeated are Jnanavaraniya, Darshanavaraniya, Mohaniya and Antaraya
  (owner, 2026-11-19); in any other run this layer never plays.
- The goal screen before the game starts, the new-move screen and the pre-fight pop-up
  were decided after this list. Claude's proposal, not approved: the goal screen keeps
  the title music; the other two keep whatever music is already playing.

## 3. Sounds (approved list, 2026-11-22)

### Menus and screens

| File | When |
|---|---|
| `ui_move.ogg` | The highlight moves to another button |
| `ui_confirm.ogg` | A button is chosen |
| `ui_back.ogg` | Going back or closing |
| `ui_type.ogg` | A letter is typed in the profile name or in the search bar |
| `ui_error.ogg` | Something cannot be done, for example an empty name |
| `ui_countdown.ogg` | Last five seconds of the 20 seconds for choosing starting moves, in both modes |

### Walking the dungeon

| File | When |
|---|---|
| `step_stone.ogg` | Footsteps in the hall, arms and combat rooms |
| `step_wood.ogg` | Footsteps on a bridge |
| `step_run.ogg` | Footsteps while the run button is held |
| `door_pass.ogg` | Passing through a door; a soft whoosh |
| `prompt_show.ogg` | A "Press Enter" prompt appears |
| `view_change.ogg` | Any hand-off between the walking view and a mode's own view |
| `save_done.ogg` | Progress is saved |

### Rope bridges

| File | When |
|---|---|
| `bridge_creak.ogg` | The bridge leans; louder as it leans further |
| `bridge_wind_warn.ogg` | Half a second before a gust, standard mode only |
| `bridge_wind.ogg` | The gust itself, standard mode only |
| `bridge_flip.ogg` | The bridge flips |
| `bridge_fall.ogg` | The cube drops out of sight; a soft falling whistle |
| `bridge_respawn.ogg` | The cube pops back at the end it started from |
| `bridge_bonus.ogg` | First attempt succeeded and the bonus is given |

### Quiz

| File | When |
|---|---|
| `quiz_open.ogg` | The question appears |
| `quiz_right.ogg` | A right choice; the quiz then closes and the move gained is shown (owner, 2026-11-25) |
| `quiz_neutral.ogg` | The no-effect choice |
| `quiz_wrong.ogg` | The wrong choice; the quiz then closes and the move lost is shown (owner, 2026-11-25) |
| `move_won.ogg` | A move is won, in a quiz or a puzzle |
| `move_lost.ogg` | A move is stripped by a wrong quiz choice, or lost after a lost fight in standard mode; soft, not harsh |

### Puzzles

The four puzzles are the approved ones, in their original rooms (see
`PUZZLE_QUIZ_DRAFT.md` section 3).

| File | When |
|---|---|
| `puzzle_bump.ogg` | The cube bumps something that moves |
| `puzzle_block.ogg` | The cube bumps something that cannot move |
| `puzzle_hint.ogg` | A kid-mode hint shows |
| `puzzle_reset.ogg` | The room resets after a miss |
| `puzzle_solved.ogg` | The puzzle is solved |
| `puzzle_lever.ogg` | Room 1 lever |
| `puzzle_sweet_roll.ogg` | Room 2 sweets rolling |
| `puzzle_button.ogg` | Room 2 floor button |
| `puzzle_gate.ogg` | Room 3 gate shutting |
| `puzzle_pad_fill.ogg` | Room 4 pad filling with light |

### Fights

One sound for each of the 14 moves, named after the move:

| Shedding moves | Shielding moves |
|---|---|
| `move_push.ogg` | `move_jelly.ogg` |
| `move_dash.ogg` | `move_hop_away.ogg` |
| `move_stomp.ogg` | `move_heal.ogg` |
| `move_cover.ogg` | `move_rock.ogg` |
| `move_sticky.ogg` | `move_anchor.ogg` |
| `move_hot_and_cold.ogg` | `move_fog.ogg` |
| `move_big_press.ogg` | `move_shape_shift.ogg` |

Move looks that changed after the first list and that the sound should match: Cover is a
cloth thrown, then the covered cube wandering and bumping into a pillar; Hot and Cold is
a touch, flames, then ice that cracks, with nothing thrown; Anchor is the cube turning
to heavy rusty iron, with no physical anchor.

| File | When |
|---|---|
| `fight_start.ogg` | The fight view opens |
| `fight_pick.ogg` | A move card is picked |
| `fight_reveal.ogg` | Both moves are revealed |
| `fight_hit.ogg` | A cube loses energy. For a karma cube this goes with its karma falling away like dust |
| `fight_blocked.ogg` | A Shielding move stops or softens a Shedding move |
| `fight_guna_glow.ogg` | A Guna-boosted move is used; plays on top of the move's own sound |
| `fight_energy_low.ogg` | A cube is at 1 energy |
| `fight_win.ogg` | The child wins |
| `fight_lose.ogg` | The child loses; gentle, with a "try again" feel |
| `fight_tie.ogg` | A tie |
| `karma_pop.ogg` | A defeated karma cube becomes dust (owner, 2026-11-23; was "pops into sparkles") |
| `guna_freed.ogg` | The Guna is freed and starts to follow the cube |
| `lamp_light.ogg` | That karma's lamp lights at its arm |
| `karma_voice_1.ogg` to `karma_voice_8.ogg` | A short cheeky sound for each karma when its fight starts |

### Score, Kevalgyan and the ending

| File | When |
|---|---|
| `points.ogg` | Points are added, in play and when the score is counted up line by line on the end of game page |
| `kevalgyan.ogg` | Kevalgyan: a bright rising chime with bells |
| `ending_merge.ogg` | The eight Gunas merge into the cube |
| `ending_shine.ogg` | The cube shines bright |
| `ending_shell.ogg` | The shell breaks apart and the soul is released; light, like thin glass, not a crash |
| `ending_rise.ogg` | The soul rises to Siddhashila |
| `ending_moksha.ogg` | Moksha: one long, still bell |
| `result_best.ogg` | The result is a new best score or best time |

## 4. Speech and karma tunes (decided 2026-11-22; file names and moments are Claude's proposal, not approved)

**Note, 2026-11-28 (DEC-075):** the owner chose "No speech in the first version". The
spoken karma names and the kid-mode quiz read aloud below are not in the first
version; the 28 files can be added later as recorded files. No language was given.
The karma tunes are not changed by this.

### Karma tunes

Decided: each karma has its own short tune as well as its own sound.

| File | Karma |
|---|---|
| `karma_tune_1.ogg` | Jnanavaraniya |
| `karma_tune_2.ogg` | Darshanavaraniya |
| `karma_tune_3.ogg` | Mohaniya |
| `karma_tune_4.ogg` | Vedaniya |
| `karma_tune_5.ogg` | Antaraya |
| `karma_tune_6.ogg` | Ayu |
| `karma_tune_7.ogg` | Nama |
| `karma_tune_8.ogg` | Gotra |

The `karma_voice` files use the same numbers. Claude's proposal, not approved: a tune is
a few seconds long, on real instruments; it plays when the cube enters that karma's
combat room, and once more, slower and brighter, when that karma's lamp lights.

### Spoken karma names

Decided: the karma names are spoken.

| File | Word spoken |
|---|---|
| `say_karma_1.ogg` to `say_karma_8.ogg` | The karma's name, in the same order as the tunes |

Claude's proposal, not approved: the name is spoken when that karma's fight starts,
after its cheeky sound, in both modes; and in a kid-mode quiz after a right choice, with
the line "This is Jnanavaraniya karma."

### Quiz read aloud in kid mode

Decided: in kid mode the quiz is read aloud.

| File | Words spoken |
|---|---|
| `say_quiz_1_question.ogg` to `say_quiz_4_question.ogg` | The kid-mode question of that room |
| `say_quiz_1_choice_1.ogg` to `say_quiz_4_choice_4.ogg` | Each of the four kid-mode choices of that room (16 files) |

Claude's proposal, not approved: the question is read when it appears; a choice is read
when the highlight rests on it; a button reads the question again. The words are in
`PUZZLE_QUIZ_DRAFT.md` section 4. If the wording of a question changes, its file must
be recorded again.

Not decided for any speech: who speaks, whether it is a recorded person or a computer
voice, and the language and accent.

## 5. Sounds for screens decided after the list (Claude's proposal, not approved)

**Note, 2026-11-28 (DEC-102):** the owner approved all six sounds below ("Approve all
six"). Also decided that day: a karma tune plays when the cube enters that karma's
combat room, and once more, slower and brighter, when its lamp lights ("Use your
suggestion", section 4); Clear Lane gets one new soft chime when the lane turns
green, the far pad uses the "puzzle solved" sound and a bump uses the "room
resets" sound; speech details are left "until speech is added". In a browser the
title page is silent until the first click or key: "Accept the silence" (DEC-104).
A karma tune plays every time the cube enters its room (DEC-110).

The screens are owner decisions; the sounds for them are not.

| File | When | The decision it serves |
|---|---|---|
| `move_new_show.ogg` | The new-move screen opens and the cube does the move once (the move's own sound plays with it) | New-move screen, 2026-11-21 |
| `prefight_open.ogg` | The pop-up for choosing 4 moves opens | Pre-fight pop-up, 2026-11-21 |
| `ui_hold.ogg` | While the button to remove a player is held for 20 seconds; a soft rising tone that stops if the button is let go | Removing a player, 2026-11-22 |
| `map_open.ogg` | The full-size map opens or closes | Full-size map button, 2026-11-22 |
| `goal_step.ogg` | Each of the four goals appears on the goal screen | Goal screen, 2026-11-22 |
| `fame_entry.ogg` | The child's place is marked on the Hall of Fame page | Hall of Fame, 2026-11-22 |

`ui_countdown.ogg` is also used for the last five seconds of the pre-fight pop-up's 20
second ring.

## 6. Counts

- Approved list: 12 music files (9 if the four arm tracks share one tune) and 79 sounds.
- Added by the owner's answers of 2026-11-22 (section 4): 8 karma tunes, 8 spoken karma
  names, 20 quiz speech files.
- Proposed in section 5: 6 sounds.

## 7. Open questions

Answered on the checklist, 2026-11-22:

1. Spoken words: "Both" (karma names spoken, and the quiz read aloud in kid mode).
2. Kind of music: "Real instruments".
3. Each karma has its own short tune: "Yes".

Not yet decided:

1. Who makes the files and plays the instruments.
2. Who speaks, in what language and accent, and whether the voice is recorded or made by
   computer.
3. When exactly each karma tune and each spoken name plays (Claude's proposal in
   section 4).
4. Settled by the owner, 2026-11-23: a defeated karma cube becomes dust. `karma_pop.ogg`
   keeps its file name; its sound should suit dust falling away, not a pop.
5. The sounds in section 5.
