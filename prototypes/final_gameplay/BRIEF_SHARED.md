# Final gameplay video: shared brief for the four build tasks

Written by Claude on 2026-11-23 for the helpers building the pieces. Working notes, not a
design document. The owner's words are in `docs/IDEATION.md` (read-only for helpers).

## What the owner asked for (verbatim, 2026-11-23)

"Update everything. This is a final decision making video before we code the game. Don't
cut corners. Show me the full gameplay. Start to end."

One video will play the game in order: title page, start screens, the dungeon from the
Central Hall to Moksha, and the score. It is stitched from separately recorded pieces:

- the dungeon run in the close camera (`prototypes/dungeon_walkthrough/index.html`),
- each fight, recorded as its own clip (`prototypes/move_samples/index.html`),
- each puzzle, recorded as its own clip (`prototypes/puzzle_samples/index.html`).

The run fades to black where a fight or puzzle clip is cut in, and fades back in after.

## Rules that every piece follows

- **Words.** The two move groups are "Shedding moves" and "Shielding moves". Never write
  attack, defend, defence, damage, hit, hurt, beat or kill on screen. A shedding move
  "sheds N energy" from a karma. Plain words a child can read. No dashes in captions.
- **Karma reaction.** A karma cube never winces. When it loses energy, dark bits of its own
  colour fall off it like dust and it keeps its size and its normal face. (Code for this:
  `dust()` and `SOFT` in `move_samples/index.html`.) The player's cube may still show its
  "ouch" face.
- **Anchor** turns a cube into rusty iron (the `rust` texture in `move_samples/index.html`).
  Rock is grey-brown stone.
- **Look.** The richer, softer, dimmer look of `dungeon_walkthrough/index.html?rich=1`
  (helpers `stoneTex`, `slabTex`, `woodTex`, `plasterTex`, `richMat`, the "rich" block
  before the main loop: dim lights, fog, light beams, paper lanterns, sparkles, bloom,
  mushrooms along the walls). Fight rooms and puzzle rooms must look like the same
  dungeon, not like the old bright brick practice room.
- **Karma colours** (approved), in the order Jnanavaraniya, Darshanavaraniya, Mohaniya,
  Vedaniya, Antaraya, Ayu, Nama, Gotra:
  `['#1f3f9a','#6d717e','#17171c','#e0a526','#4b2a7a','#9c4a24','#2fbf4f','#c27a3a']`.
  Each karma cube also wears its headgear, as in the walkthrough.
- **All artwork is made from code.** No downloaded images, models or sounds.
- **No sound** in these recordings.

## The run, in order (kid mode, player "Mira" with an amber cube)

Start: the child holds Push and Jelly.

| Step | Where | What happens | Moves held after |
|---|---|---|---|
| 1 | Central Hall | start, look round, lamps and stars | 2 |
| 2 | Room 1 (dot room of arm 1) | quiz: Anchor, Big Press. Puzzle 1: gives Push (already held) | 4 |
| 3 | Jnanavaraniya room | fight F1, win | 4 |
| 4 | Darshanavaraniya room | fight F2, win | 4 |
| 5 | Room 2 | quiz: Fog, Rock. Puzzle 2: Hop Away, Heal | 8 |
| 6 | Mohaniya room | fight F3a, lose (kid mode: nothing taken), then F3b, win | 8 |
| 7 | Room 3 | quiz: Hot and Cold, Cover. Puzzle 3: Stomp | 11 |
| 8 | Antaraya room | fight F4, win, then Kevalgyan (the first four defeated are the right four) | 11 |
| 9 | Ayu room | fight F5, win | 11 |
| 10 | Vedaniya room | fight F6, win | 11 |
| 11 | Room 4 | quiz: Shape-Shift, Sticky. Puzzle 4: Dash, Jelly (Jelly already held) | 14 |
| 12 | Nama room | fight F7, win | 14 |
| 13 | Gotra room | fight F8, win | 14 |
| 14 | Central Hall | all eight lamps lit, Gunas merge, Moksha, soul rises to Siddhashila, score | 14 |

The four moves the child takes into each fight (fixed, so the pieces agree):

| Fight | Karma (signature) | The child's four moves |
|---|---|---|
| F1 | Jnanavaraniya (Cover) | Push, Big Press, Jelly, Anchor |
| F2 | Darshanavaraniya (Fog) | Push, Big Press, Jelly, Anchor |
| F3a | Mohaniya (Sticky), lost | Push, Big Press, Jelly, Rock |
| F3b | Mohaniya (Sticky), won | Big Press, Push, Fog, Heal |
| F4 | Antaraya (Rock) | Hot and Cold, Stomp, Fog, Heal |
| F5 | Ayu (Anchor) | Hot and Cold, Cover, Rock, Hop Away |
| F6 | Vedaniya (Hot and Cold) | Stomp, Big Press, Anchor, Heal |
| F7 | Nama (Shape-Shift) | Sticky, Hot and Cold, Shape-Shift, Jelly |
| F8 | Gotra (Big Press) | Dash, Sticky, Shape-Shift, Rock |

Between them the fights use all 14 moves. If the combat rules in `docs/COMBAT_DRAFT.md`
make one of these line-ups impossible for the result wanted, change as little as possible
and report the change.

## Recording, so three helpers can record at the same time

- Frames are 960x540 JPEG at 20 frames per second, posted to a local receiver:
  `python "D:/Jain_game_workspace/Karma Dungeon/prototypes/tools/shot_server.py" <folder> <port>`
  (run it in the background). **Use only your own port** (given in your task). Port 8766
  belongs to the main session. Add a `port` URL parameter to your page if it has none.
- Put frames in your own folder under
  `C:/Users/rahi1/AppData/Local/Temp/claude/b65f6513233f542e/a4d0fdfe-2f3c-45f8-9516-fb8d075b3cad/scratchpad/final/<your name>/`.
- Preview servers are in `D:/Jain_game_workspace/.claude/launch.json` (start with
  `preview_start` by name). **Open your own browser tab** (`tabs_create`), pass its tabId on
  every browser call, and never touch a tab you did not create. Never stop a preview
  server or kill a process that is not yours.
- The browser pane's size can be reset to 0x0 at any moment. In recording mode, **give the
  renderer a fixed 960x540 size** and do not follow the window size, and check your first
  frames are not blank or black before recording the rest.
- The pages already have a fake clock for recording (`step(1/20)` in `__record`). Never use
  `setTimeout` or real time inside animations; use the page's `tween` and `wait`.
- ffmpeg: `/d/Software/ffmpeg/bin/ffmpeg -y -loglevel error -framerate 20 -i x_%04d.jpg -c:v libx264 -pix_fmt yuv420p -crf 22 out.mp4`
- Wait for a recording in the foreground with a shell loop on the frame files (the page's
  own "done" flag is hard to poll while the pane is hidden).
- Check your work on contact sheets of still frames (PIL), and say in your report what you
  did not check.
- Multi-line patches: write a Python script with the Write tool and run it. Bash heredocs
  containing quotes have failed on this PC.
- Edit only the files your task names. Do not edit `docs/IDEATION.md`.
- Anything you invent that the owner has not decided is "Claude's proposal, not approved".
  List each one in your report.
