# Decision Log

Why things are the way they are in *Karma Dungeon*. Append only: new entries go at the
end of their section, old entries are never edited or deleted. A changed decision gets
a new entry that names the one it replaces.

Every entry names who decided and the date. The owner's own words are in
`docs/IDEATION.md`; this log points to them and does not repeat the game design, which
is listed by topic in `docs/DECISIONS_SUMMARY.md`.

## Phase 0: Ideation and game design (2026-11-15 to 2026-11-26)

* **Record:** Every owner decision from this phase is in `IDEATION.md` (owner's exact
  words, dated) and `DECISIONS_SUMMARY.md` (by topic). The phase closed when the owner
  approved the final check before coding on 2026-11-26 (`DECISIONS_SUMMARY.md` §18).
  * *Why it is not copied here:* two copies of the same decisions would drift apart.

## Phase 1: Formal setup (2026-11-26)

* **Decision (owner, 2026-11-26):** Start formal setup in the Path to Moksha style,
  with GitHub and version control (DEC-014 in `CANONICAL_JOURNAL.md`).
  * *Replaces:* the checklist answers of 2026-11-22, formal setup "After all approvals"
    and save in git "Not yet". The final check was approved the same day, so "after all
    approvals" has been met.
* **Proposal (Claude, 2026-11-26, not approved):** File roles. Charter:
  `docs/CANONICAL_JOURNAL.md`. Checklist and open questions: `docs/TASKS.md` (in the
  place of Path to Moksha's `V2_TASKS.md`; this game has no version 1). Log: this
  file. Release test: `docs/PLAYTEST_CHECKLIST.md`. Working rules: `CLAUDE.md`.
  `IDEATION.md` and `DECISIONS_SUMMARY.md` stay the source of truth as they are.
  * *Why:* the owner asked for the Path to Moksha layout (2026-11-15, 2026-11-26) and
    those are its files. No second set of design files was made.
* **Proposal (Claude, 2026-11-26, not approved):** `.gitignore` keeps out the Godot 4
  cache (`.godot/`), build output (web and exe), every video (`*.mp4` and similar) and
  recorded frame folders.
  * *Why:* `prototypes/` is 1.2 GB, of which about 1,135 MB is `.mp4` video and about
    36 MB is everything else (measured 2026-11-26). The approved reference video alone
    is 186 MB. The pictures, sample pages and helper scripts stay in git.
* **Written (Claude, 2026-11-26):** `CLAUDE.md` working rules, as a proposal for the
  owner to approve (checklist F13). Until approved, the rules are advice only.
* **Correction (Claude, 2026-11-26):** `DECISIONS_SUMMARY.md` section 1 still read
  "Save in git: Not yet" with nothing after it. One line was added there for the
  2026-11-26 decision, and its status line now says 2026-11-26.
* **Decisions (owner, 2026-11-26, checklist "Formal setup (26 November)"):** DEC-017
  to DEC-026 in `CANONICAL_JOURNAL.md` section 7, with the owner's exact words. The
  file roles, the phases, `CLAUDE.md`, P-1 and P-2 above stop being proposals: the
  owner approved them.
  * *Why it matters:* `CLAUDE.md` now binds every session (F13, F18), and the charter
    moves to v0.2.
* **Decision (owner, 2026-11-26):** Screenshots of other games stay out of GitHub
  (DEC-020). `docs/reference_screenshots/` is added to `.gitignore`, with a comment
  giving the owner's answer.
  * *Note (Claude):* the folder also holds the owner's own two rusty-chain photos, so
    they are left out as well. Asked as `TASKS.md` Q19b; not decided.
* **Decision (owner, 2026-11-26):** The stop reason "if test children could not finish
  the first fight" is dropped. Owner: *"Ignore it. I do not remember context anymore"*
  (fs_firstfight). Claude's reading, not confirmed: "Ignore it" drops that one reason;
  the other stop reasons of 2026-11-22 stand. No date was given (F12, `TASKS.md` Q5b).
* **Judgement (Claude, 2026-11-26) on the Definition of Done answer (DEC-026):** the
  owner's note repeats the proposed wording almost word for word. It is taken as
  agreement with the wording, not as a say-back in the owner's own words. That is
  enough for Phase 1, where the DoD is not a checklist item. Still needed before the
  Requirements Gate: answers to `TASKS.md` Q33 (item 5: same device only, or between
  Paathshala and home), Q34 (item 9: how many children, where) and Q35 (item 10: what
  the volunteer gets). The note leaves these three out, and item 5 can be read two
  ways that lead to different builds.
* **Decision (owner, 2026-11-27, typed in chat, not ticked):** The GitHub repository
  is "KarmaDungeon" (DEC-027), replacing the name "Karma_Dungeon" answered on
  2026-11-26 (DEC-019). Owner: *"https://github.com/rahijaingithub/KarmaDungeon:
  Repository created."*
  * *Why:* the repository was created under that name, and the first push went there.
    Checked 2026-11-27: `git remote -v` shows
    `https://github.com/rahijaingithub/KarmaDungeon.git`; `git ls-remote origin`
    shows `refs/heads/main` at 3e778cb, equal to local `HEAD`. The push itself was run
    by the coordinator, not by Claude in this session.
* **Decision (owner, 2026-11-27, typed in chat, not ticked):** The three remaining stop
  reasons are checked at the playtest with children (DEC-028). Owner: *"I agree"*, to
  Claude's suggestion "At the playtest with children". Closes F12.
  * *Note (Claude):* this is a check point, not a calendar date. Risk R-08.
* **Decision (owner, 2026-11-27, typed in chat, not ticked):** The owner's two
  rusty-chain photos stay out of GitHub (DEC-029): *"Stay Out."* `.gitignore`
  unchanged: `docs/reference_screenshots/` stays left out as a whole.
* **Gate (Claude, 2026-11-27):** Phase 1 checklist: 17 complete, 1 n/a (F8), 2
  bypassed (F6, F7), 0 incomplete. Phase 1 is closed. Charter issued as v1.0. Phase 2
  (requirements and technical design) is open; its checklist is in `docs/TASKS.md`.
  Nothing in Phase 2 has been drafted.

## Phase 2: Requirements and technical design (opened 2026-11-27)

- **2026-11-27. First technical design answers** (typed by the owner in chat, not
  ticked on the checklist; full words in `IDEATION.md`, entry 2026-11-27).
  - **DEC-030, web hosting (Q12):** GitHub Pages. Claude suggested it because it is
    free and serves from the public repository; owner: *"I accept."* Not answered: who
    keeps it running.
  - **DEC-031, programs (Q17):** *"Both version"*: a Windows exe and a Mac version,
    besides the web version. How the Mac version is made and tested from a Windows PC
    is not decided (Design Gate D7).
  - **DEC-032, playtest (Q34):** *"None. Will happen after I test it myself
    successfully"*. No number of children, place or date is set. The playtest comes
    after the owner's own successful test. R-08 stays open.
  - **DEC-033, stall volunteer (Q35):** *"Stall volunteer will get teh game link."*
    This replaced *"Nothing."* written a few minutes earlier.
  - **Not locked, saving and Hall of Fame (Q13/Q33):** the owner prefers that progress
    follows the child (*"How will it follow them? I prefer follow them"*) and one
    shared online Hall of Fame (*"I prefer 1 shared online"*). The owner asked how
    following would work, so the method is open. Why it matters: GitHub Pages only
    serves files and cannot store anything, so both wishes need a separate online
    store, and children's names or progress would be kept online and shown to anyone
    who has the link (DEC-021). Claude's options were put to the owner on 2026-11-27
    (checklist items td2_*). Raised as risk R-09.
- **2026-11-27, later. No login and no code.** Owner, in chat: *"Game has no login or
  any such concept. When they start game, they will select their existing
  character."* This rules out both of Claude's options (child's code, adult login).
  Claude's reading, not confirmed: one list of characters is kept online and shown on
  every computer, and the child picks their own from it. Not locked until the owner
  confirms the reading. What follows from it, for the owner to weigh: anyone who has
  the link sees every character's name and can play as any character, and the list
  grows with every child who has the link (DEC-021), not only the 20 to 30 Paathshala
  children. Still part of R-09.
- **2026-11-27, later still. DEC-034 and DEC-035 locked.** Owner, after reading the
  consequences above: *"Yes, one shared list"*.
  - **DEC-034, saving (Q13/Q33):** no login and no code. One list of characters is
    kept online and shown on every computer; the child selects their existing
    character.
  - **DEC-035, Hall of Fame:** one shared online Hall of Fame (*"I prefer 1 shared
    online"*). Claude's reading, not confirmed: it shows the names on the shared
    character list.
  Accepted with it, as told to the owner: names are visible to anyone with the link,
  any character can be played by anyone, the list is not limited to the Paathshala.
  Still open for Design Gate D3: which online store, who creates its account (only the
  owner can), what happens with no internet, and how a full list stays usable. R-09
  stays open until D3 is written.
- **2026-11-27, second technical design answers** (checklist items t3_*; full words in
  `IDEATION.md`).
  - **DEC-036, Godot set-up (Q11):** *"Use your suggestion"*: the newest stable Godot 4
    on the day the build starts, a folder named "game" inside this project, GDScript,
    tests with the GUT add-on.
  - **DEC-037, sound (Q14):** *"Computer-made sound for now"*. Sets aside "Real
    instruments" (2026-11-22) for now. Who records real sound later: not answered.
  - **DEC-038, karma colours (Q15):** *"No check needed"*. No teacher check.
  - **DEC-039, fights (Q20):** *"No need"* for a teacher or elder to see them first.
  - **DEC-040, look C (Q16):** *"Use your suggestion"*: the brighter colours are built
    into the lights and materials and checked side by side with the approved video.
  - **DEC-041, reference video (Q18):** *"Leave it only on this PC"*. Accepted risk
    R-10: one copy only.
  - **DEC-042, credits (Q21):** "Developed by Rahi Jain and Shweta Ajmera, Digamber
    Paathshala, JSOT": *"Yes, exactly this"*.
  - **DEC-044, who keeps the link running (Q12):** tick "Someone else, see note", note
    *"I have the github account."* The tick and the note pointed different ways.
    Claude asked; owner, 2026-11-27: *"Yes."* to the reading that the owner holds the
    GitHub account and keeps the link running.
  - **Conflict C-01, the online store:** *"No Online account."* See Conflicts.
- **2026-11-27, the last game rules** (checklist items gr_*; batch 3, Q22 to Q32).
  - **DEC-045 (Q22):** pre-fight pop-up with no full last line-up: empty places are
    filled with the first moves the child holds, keeping at least one Shedding move.
    *"Use your suggestion"*.
  - **DEC-046 (Q23):** *"Pop-up time counts"* on the combat clock. Chosen against
    Claude's suggestion.
  - **DEC-047 (Q24):** a defeated karma: *"No, it stays defeated"* for that run.
  - **DEC-048 (Q25):** standard mode, a lost move can be won back: *"Yes, in its
    room"*.
  - **DEC-049 (Q27):** Quiet Pad: *"No single solve can give two moves."* This corrects
    Claude's reading of 2026-11-23. Asked which move comes first, the owner said:
    *"Quiet Pad should only give 1 move or add one more puzzle to Quiet pad"*. Open:
    the owner's choice between the two. If one move only, the other of Dash and Jelly
    has no room that gives it (all 14 moves are in the four rooms, each once, approved
    2026-11-22). If a second puzzle or way, it has to be designed and shown as a
    sample. The approved video shows one solve giving both, which no longer holds.
  - **DEC-055, Room 4 has two ways (2026-11-27):** *"I accept your suggestion and
    create sample video for approval"*. Way 1, Quiet Pad as approved, gives Jelly. Way
    2, a second pad on the far wall reached by walking straight across when the shapes
    leave a clear lane, gives Dash. Way 2 is not approved until the owner has seen its
    sample video.
  - **DEC-050 (Q28):** kid-mode quiz: *"No extra hint"*.
  - **DEC-051 (Q29):** a puzzle that gives two moves scores *"50 for each move"*.
  - **DEC-052 (Q30):** map dimming, a move already held on entering: *"Counts as
    won"*.
  - **DEC-053 (Q31):** starting moves screen: *"Yes, only the six basic moves"*.
  - **DEC-054 (Q32):** Bheel se Mahavir: *"No mention needed"*.
  - **DEC-056, Room 4 sample approved (2026-11-27, checklist r4_*):** way 2 Clear Lane
    gives Dash, *Approved*; way 1 Quiet Pad gives Jelly only, *Approved*; *"Green lane
    in both modes"*; the lane's open time is the *"Same in both modes"* (against
    Claude's suggestion of longer in kid mode). Sample:
    `prototypes/room4_two_ways_sample.mp4`.
  - **DEC-057 to DEC-068, gaps from the build list (2026-11-27, checklist gp_*):**
    057 a cube with no move left does nothing, the karma still plays; 058 *"Each move
    scores once"*; 059 starting moves: the picked move is kept, the missing one gets
    its default; 060 a lost move: *"Light stays dimmed"* on the map (against Claude's
    suggestion); 061 *"New random moves each try"* for the karma; 062 Hall of Fame
    ranked by score, earlier stays higher on a tie, row shows place, cube, name and
    score, once per mode list; 063 Quiet Pad: any key, button, stick move or click is
    a press; 064 names up to 12 letters, no two the same on one computer, letter board
    for a controller; 065 the game saves after every room, fight and bridge, and Esc
    or the menu button opens "Stop for now?"; 066 Quit goes to the title page on the
    web and closes the exe; 067 fight camera rests in side view and may move a little
    during a move; 068 speeds and sizes start from the approved video's numbers. All
    *"Use your suggestion"* unless quoted.
  - **DEC-069 (2026-11-27, typed in chat):** *"Yes, add "the Mac version runs"."*
    Added to the release Definition of Done as item 2b. Closes Q37.
  - **2026-11-27, Q26 done: fight simulation re-run for the approved room table.**
    Scripts and output: `tools/fight_sim/`. The earlier script was not found; the
    method was rebuilt from `COMBAT_DRAFT.md` section 6 and reproduces its numbers
    (2 moves: 1% wins; all 14, best four, no Guna: 76%; with Gunas: 86%).
    New finding, child playing sensibly with the two default starting moves plus the
    moves of that arm's own room, win chance against that arm's karmas: Room 1
    Jnanavaraniya 18%, Darshanavaraniya 37%; Room 2 Mohaniya 11%, Vedaniya 6%; Room 3
    Antaraya 83%, Ayu 79%; Room 4 Nama 33%, Gotra 21%. Room 2 gives four Shielding
    moves and no Shedding move, so its karmas are close to unwinnable with its own
    moves; Room 3 is close to a gift. With all 14 moves every karma is 60% or better.
    This tests the owner's rule of 2026-11-22 ("Each puzzle and quiz rooms give those
    moves which are relevant to defeat the karma rooms connected to it."): the table
    does not deliver it for Room 2. Risk R-11, OPEN, put to the owner 2026-11-27.
    Limits: a model, not a playtest; the karma plays at random; a no-move round is
    taken as a full unshielded hit.
  - **2026-11-27, swap search (owner: "Yes, test swaps"). Claude's proposal, not
    approved.** Every table was scored exactly (puzzle rewards only: 180 tables; quiz
    rewards only: 2,520; both: 453,600; `tools/fight_sim/swap_*`). Puzzle rewards
    alone cannot fix Room 2 (best worst-karma 14%). Proposed "table C": Room 1 quiz
    Big Press, Shape-Shift, puzzle Heal; Room 2 quiz Hot and Cold, Fog, puzzle Stomp
    (buttons way), Hop Away (lanes way); Room 3 quiz Cover, Rock, puzzle Push; Room 4
    quiz Sticky, Anchor, puzzle Jelly (Quiet Pad), Dash (Clear Lane). Win chance with
    own-room moves, sensible play: 41, 56, 46, 47, 31, 37, 33, 25 (worst 25, was 6;
    best 56, was 83). Quiz questions and choices do not change, only the move each
    right answer gives. Known cost: Covered Lamps would give Heal and Closing Gates
    Push, and a child who started with that move gains nothing new there; the puzzle
    stories were not checked against the new rewards. Put to the owner 2026-11-27.
  - **DEC-070, new room table (2026-11-27, typed in chat):** *"Approve new table"*.
    Table C above replaces the table of 2026-11-22. Room 1: quiz Big Press,
    Shape-Shift; puzzle Covered Lamps gives Heal by either way. Room 2: quiz Hot and
    Cold, Fog; Rolling Sweets gives Stomp by the buttons way and Hop Away by the lanes
    way. Room 3: quiz Cover, Rock; Closing Gates gives Push. Room 4: quiz Sticky,
    Anchor; Quiet Pad gives Jelly, Clear Lane gives Dash. Why: with its own room's
    moves the worst karma goes from 6% to 25% in the simulation, which serves the
    owner's rule that a room's moves help against its karmas. Accepted with it, as
    told to the owner: Room 3 becomes much harder; the approved video shows the old
    rewards; a child who started with Heal or Push gains nothing new from that puzzle.
    Claude's reading, not confirmed: in each quiz the incoming move takes the right
    answer of the move that left. R-11 closed by this decision; still a model, not a
    playtest.
  - **DEC-071 (2026-11-27, typed in chat) replaces DEC-070:** *"Move back to old
    table. I am fine with skewed winning chances"*. The room table of 2026-11-22 is
    current again: Room 1 quiz Anchor, Big Press, puzzle Push; Room 2 quiz Fog, Rock,
    puzzle Hop Away (lanes way), Heal (buttons way); Room 3 quiz Hot and Cold, Cover,
    puzzle Stomp; Room 4 quiz Shape-Shift, Sticky, puzzle Jelly (Quiet Pad), Dash
    (Clear Lane, DEC-055/056). The quiz answer pairing approved 2026-11-25 stands
    again. R-11 (Room 2's karmas near unwinnable with its own moves, Room 3's easy) is
    ACCEPTED by the owner. DEC-070 was in force for part of one day and nothing was
    built on it.
  - Earlier note: Q26 (re-run the fight simulation for the approved room table) is Claude's job, not
    an owner question; still to do.
- **2026-11-27, review of the entries above against `IDEATION.md` (Claude).** The
  entries above are left as written; these notes correct or sharpen them.
  - **DEC-034, "no code":** the owner's words are *"Game has no login or any such
    concept."* "No code" is Claude's reading of "any such concept" (`IDEATION.md`
    marks it so). Not wrong to build from, but it is a reading.
  - **DEC-035:** the owner's word was *"I prefer"*. The confirming *"Yes, one shared
    list"* answered a question about the character list, not the Hall of Fame. So
    DEC-035 was a preference recorded as a decision. No harm now: DEC-043 replaces it.
  - **DEC-043:** the owner's words are *"No online account."*. That this means "each
    computer keeps characters, progress and the Hall of Fame" is Claude's reading, not
    confirmed (`IDEATION.md`). It is the only one of the two choices that needs no
    account, so it is kept as the rule. But after it the owner asked *"Since game is
    hosted on github, can't github save the hall of fame?"*. Claude's answer (a file
    the owner updates by hand) was put to the owner as a choice and is not answered.
    So the Hall of Fame part of C-01 is closed for now, with one question open
    (`TASKS.md` Q36). The `IDEATION.md` entry does not say whether *"No online
    account."* was typed or ticked; the charter calls it "message".
  - **DEC-044:** it rests on a tick, a note and a typed *"Yes."*. The charter had it
    under "ticked on the checklist"; corrected there.
  - **DEC-031:** "a Windows exe and a Mac version" is Claude's reading of *"Both
    version"* (`IDEATION.md` marks it so).
  - **DEC-037:** "set aside for now, not for good" is Claude's reading of "for now".
  - **DEC-055:** a message, not a checklist tick (`IDEATION.md`).
  - Charter `CANONICAL_JOURNAL.md` moved to v1.1: DEC-030 to DEC-068 written out one by
    one, in number order, each marked ticked, typed in chat or message.
- **2026-11-28, technical design answers** (ticked on the checklist section "Technical
  design questions (27 November)"; exact words in `IDEATION.md` and in
  `CANONICAL_JOURNAL.md` §7). Ten of eleven answered; tq_godot not answered (Q39).
  - **DEC-072:** the Paathshala plays by the web link too.
  - **DEC-073:** the Mac version: *"Both options should work."* Claude's reading, not
    confirmed: a Mac download with Apple's warning and written steps, and the web
    link. The note also says the Paathshala has a digital board with website access
    and permission to connect a laptop. Which laptop, Windows version and browser: not
    established. Who tries the download on a real Mac: not named (R-11).
  - **DEC-074:** GitHub Actions builds, tests and publishes on every push; the owner
    switches GitHub Pages on once.
  - **DEC-075:** *"No speech in the first version"*. No language given. Sets aside
    "Spoken words: Both" (DEC-016) for the first version.
  - **DEC-076:** the test minimum as suggested.
  - **DEC-077:** the owner leaves the frame-rate target to Claude: *"You define fps
    accordingly"*, on the condition *"I do not want game to look slow or lagging"*.
    * *What was checked first, as the owner asked:* the Path to Moksha notes, read on
      2026-11-28 (60 fps cap in `settings.py` line 72 and `main.py` line 125; the
      `dt * 60` rule in its `CLAUDE.md` line 74; tests at 60 and 30 fps in its
      `DECISION_LOG.md` line 349; a non-development machine in its playtest
      checklist). No frame-rate fault is recorded in the files searched.
    * *Claude's definition under the owner's delegation; the numbers are Claude's and
      are tuned by measurement:* aim 60, never under 30 on the fixed test walk; time,
      not frames, drives movement and timers, with rule tests equal at 60 and 30 steps
      a second; costly effects turn down in steps after 3 seconds under 45, with an
      Auto / Low / High setting; the Low look goes to the owner as a picture before it
      ships; measured on this PC and at least one other PC before release. Written in
      full in `CANONICAL_JOURNAL.md` §7.
    * *Why these are thresholds now:* they are written before any measurement, so a
      later change goes in this log as a dated note, not as an edit.
    * *Not approved:* the load-time target (20 seconds first, 5 later). It was in the
      suggestion; the owner's note does not mention it.
  - **DEC-078:** each computer keeps its own Hall of Fame. Closes Q36 and the open part
    of C-01 noted in the review of 2026-11-27.
  - **DEC-079:** the licence notice as suggested.
  - **DEC-080:** standard mode, a fight left in the middle counts as lost; kid mode, it
    costs nothing.
  - **DEC-081:** the build list `docs/REQUIREMENTS.md`: *"Approved"*. Approved as
    committed at 15bf9d2 (216 items; its header still read "Draft, not approved"). It
    still lists open gaps G-09 to G-11, G-13, G-17 to G-23 and open clash C-2. The
    approval does not close those (Requirements Gate, `TASKS.md`).
- **2026-11-28, Requirements Gate (Claude):** not passed. 2 of 6 items complete (R2,
  R3). Blocking: R1 (most items have no check, G-22), R4 (playtest pass/fail not
  written), R5 (gaps G-09, G-10, G-11, G-13, G-17, G-18, G-23 undecided), R6 (clash
  C-2 open). Detail in `TASKS.md`.
- **2026-11-28, follow-up answers** (ticked on the checklist section "Technical design,
  follow-up questions (28 November)"; no notes typed; exact words in `IDEATION.md` and
  `CANONICAL_JOURNAL.md` §7).
  - **DEC-082:** the newest stable Godot 4 that GUT supports on the day the build
    starts. Refines DEC-036; closes Q39.
  - **DEC-083:** the Paathshala laptop: *"You can not test on it"*. Its owner, Windows
    version and browser stay unknown. DEC-077 (e) has no named second PC (R-12).
  - **DEC-084:** saved characters in one browser at the Paathshala: *"I accept this
    risk"* (R-13).
  - **DEC-085:** the Mac download: *"Ship it untested, as a written risk"* (R-11
    accepted). Opens conflict C-04 with Definition of Done item 2b.
  - **DEC-086:** standard mode, Esc in a fight warns "This fight will count as lost."
    before the child confirms; kid mode, no warning, nothing lost.
  - **DEC-087:** a power cut or browser crash in a fight counts as lost in standard
    mode: *"Accepted"*.
  - **DEC-088:** first load within 20 seconds on the web link, within 5 seconds after.
    The load-time target stops being Claude's proposal.
  - **DEC-089:** *"No line; the game decides by itself"*. Claude's reading, not
    confirmed: no quality line on Settings. Replaces the Auto / Low / High setting of
    DEC-077 (c). Note: DEC-092 approves REQ-PERF-03, which still names that setting;
    DEC-089 is the specific answer to that one point, so it is read as winning
    (Claude's reading). The Low look picture (DEC-077 d) stands.
  - **DEC-090:** *"Newer rules win"*; the video is the reference for look and feel
    only. Closes clash C-2 of `REQUIREMENTS.md`.
  - **DEC-091:** *"Write checks step by step"*. The checks for the 147 build-list
    points without one are written in the build step that makes each point, before
    that step is called done. An owner-instructed deferral of R1's check part; see the
    bypass log.
  - **DEC-092:** the eleven build-list points added on 2026-11-28: *"Approved"*.
    `REQUIREMENTS.md` now has 227 items (counted 2026-11-28 in commit d1c4de9): 222
    carry their own "Source:" line, and the five REQ-PERF items share the group source
    above them (DEC-077).
- **2026-11-28, Requirements Gate rerun (Claude):** not passed. Complete R2, R3;
  bypassed R1 (checks deferred by DEC-091); incomplete R4, R5, R6. Blocking: R4 (the
  playtest pass/fail is not written and approved), R5 (G-09, G-10, G-11 tunes, G-13,
  G-17, G-18, G-23), R6 (conflict C-04). Drafts in `docs/DRAFTS_ROUND5.md` are not
  approved and are not counted.
- **2026-11-28, round 5 answers** (ticked on five checklist sections; 38 of 39
  answered; exact words in `IDEATION.md` and `CANONICAL_JOURNAL.md` §7, DEC-093 to
  DEC-104). In short:
  - **DEC-093** closes conflict C-04: Definition of Done 2b counts as done when the
    Mac download builds without errors and the web link works as the fallback, with
    the risk written down.
  - **DEC-094** *"This PC only, risk accepted"*: replaces DEC-077 (e). R-12 accepted.
  - **DEC-095** the clock stops while the "Stop for now?" box is open in a fight
    (against Claude's suggestion).
  - **DEC-096** REQ-FIGHT-29 and REQ-PERF-06 approved.
  - **DEC-097** `docs/TECHNICAL_DESIGN.md` *"Approved"*, as committed at 5f6e109,
    knowing 23 points are marked "not verified" and Claude's proposals in it stay
    proposals. R-14.
  - **DEC-098** words on screen approved, with "Absolute Knowledge" under Kevalgyan
    and "Sheds up to N energy" (Claude's reading that "up to" applies to every
    Shedding line, not confirmed); the teaching line shows after a wrong answer; one
    wording for both modes outside the quiz. Closes G-09, G-10.
  - **DEC-099** a Guna is a small light in its karma's colour. Closes G-13.
  - **DEC-100** the five playtest lines approved; *"No number, I judge by watching"*;
    the owner judges the teaching; *"I decide on the day"* after a fail. Closes R4.
    R-15.
  - **DEC-101** small rules (a won-back starting move scores 50 once, closes G-23;
    clock of a left fight up to the last finished round; nothing lost when closing in
    the choose-4 pop-up; a removed player's Hall of Fame place stays, against Claude's
    suggestion; Continue where it last saved; names A to Z, 0 to 9 and space; settings
    for the computer).
  - **DEC-102** sound: tune timing, the six extra sounds, the Clear Lane sound
    approved; speech details left until speech is added. Closes G-11.
  - **DEC-103** quiz wording *"Approve as written"*. Closes G-17.
  - **DEC-104** web and exe on one computer: *"Accept, show nothing"* (closes G-18);
    the silent web title page accepted; the exe from the GitHub page and a USB stick.
  - **Not answered:** r5_q_comeback (what the child sees on coming back after leaving
    a fight; gap G-24).
- **2026-11-28, Requirements Gate and Design Gate run (Claude).** Requirements Gate:
  not passed, one item short. R1 bypassed (check part, DEC-091); R2, R3, R4, R6
  complete; R5 incomplete only because r5_q_comeback is unanswered. Design Gate: every
  item complete or n/a (D5), but it cannot close before the Requirements Gate (the
  order set in `TASKS.md`). Phase 2 does not pass yet. Detail in `TASKS.md`.
  * *Note on versions:* the build list and the technical design are being edited
    after their approvals, to carry DEC-093 to DEC-104. DEC-081 says a changed list
    needs a fresh approval; the same applies to the design (DEC-097, approved as
    5f6e109). One tick naming the final commit would cover both.
- **2026-11-28, last points before building** (ticked on the checklist section "Last
  points before building (28 November)"; all eight answered; exact words in
  `IDEATION.md` and `CANONICAL_JOURNAL.md` §7, DEC-105 to DEC-112).
  - **DEC-105:** coming back after leaving a fight, *"Nothing in either mode"*
    (against Claude's suggestion). The fight still counts as lost in standard mode
    (DEC-080, DEC-087 unchanged). Closes G-24 and Q44.
  - **DEC-106:** a removed player's name, where the Hall of Fame place stays: *"No, it
    stays taken"* (against Claude's suggestion). A removed child with no Hall of Fame
    place was not asked; Claude's proposal, not approved: free again (R-16).
  - **DEC-107:** *"No way in the first version"* to take a kept place off the Hall of
    Fame.
  - **DEC-108:** the "Sheds up to N energy" line stays the same on a boosted move; the
    fight caption shows the real number lost.
  - **DEC-109:** teaching lines after a wrong answer get a capital and a full stop,
    words unchanged.
  - **DEC-110:** the five small choices approved as shown. One of them, "If the game is
    closed during the choose-4 pop-up, that pop-up time is not counted", is an
    exception to DEC-046 ("Pop-up time counts") for a closed game only; both stand.
  - **DEC-111:** *"Yes, update these lines"* in `CLAUDE.md`. The lines are changed by
    the documents agent; this log does not change `CLAUDE.md`.
  - **DEC-112:** *"Approved, start building"*: the build list (242 points) and the
    technical design approved as they stand at af3980a, with DEC-105 to DEC-112 written
    in. Closes Q45 and the fresh-approval point noted above.
- **2026-11-28, Requirements Gate and Design Gate (Claude): both passed.**
  - Requirements Gate: R1 bypassed in its check part only (DEC-091); R2 to R6
    complete. Checked in af3980a: 242 build-list points in 21 groups, every one with
    its own Source line or its group's source.
  - **Judgement on R5:** one small point is still open, the name of a removed child
    with no Hall of Fame place (R-16). The approved build list records it as not
    decided, and the owner approved that list and said *"start building"* (DEC-112).
    Read as put off with a named risk, which is what R5 allows. Claude's judgement;
    it can be put to the owner if wanted.
  - Design Gate: D1 to D4 and D6 to D14 complete, D5 n/a. D13 checked in af3980a: the
    design's trace table (section 10.1) covers the same 21 groups and adds up to 242.
  - **Phase 2 closed 2026-11-28. Phase 3 (build in Godot 4) opened, step 0 first.**
    Charter v1.5.

## Phase 3: Build in Godot 4 (opened 2026-11-28)

* **Baseline:** `docs/REQUIREMENTS.md` and `docs/TECHNICAL_DESIGN.md` as approved by
  DEC-112 (af3980a plus DEC-105 to DEC-112). A change to either from here goes through
  a dated owner statement and an entry in this section.
* **Order:** the approved design's build steps 0 to 15 (`TECHNICAL_DESIGN.md`, build
  order table), web first (DEC-025). A step is done only when its checks are written
  (DEC-091) and no test fails (DEC-076).
* **Open at step 0:** the owner switches GitHub Pages on once (DEC-074;
  `TECHNICAL_DESIGN.md` 6.1). Step 0's check in the design says the link opens "on
  this PC **and on the Paathshala's board or laptop**"; Claude cannot test on the
  laptop (DEC-083), so that part of the check is the owner's to do.
* **2026-11-28, owner instruction (typed in chat; `IDEATION.md`):** *"Yes, download.
  But make sure you do it in software folder of d drive."* No DEC number was given.
  Godot 4.7.2-stable (editor and export templates) and GUT 9.7.1 are in
  `D:\Software\Godot`, run self-contained (a `._sc_` file there), so editor data and
  templates stay on D:. A copy of GUT is in `game/addons/gut` (with its `LICENSE.md`),
  because it must be inside the project. Checked by the governance agent on
  2026-11-28: the files and the `._sc_` marker exist; the build agent reports the
  checksums matched Godot's `SHA512-SUMS.txt`.
* **2026-11-28, build step 0: built and pushed (commit 06b741e), not done.**
  * *Built* (files checked present): `game/project.godot` (Compatibility renderer,
    `gl_compatibility`); `game/screens/step0` (set-up check page: one sky cube on a
    floor; facts shown: browser, graphics chip, screen, pictures a second, load
    time; a name saved and found again; a click makes a tone made in code; a
    controller button named); `game/core/safe_file.gd`; `game/core/make_licences.gd`;
    `game/tests/test_safe_file.gd` (6 tests); `tools/run_tests.sh`;
    `game/export_presets.cfg` (Web, threads off); `.github/workflows/web.yml` (test,
    build, publish to Pages on push; checks Godot's download with `sha512sum -c`). No
    credentials, `.godot/`, exe or wasm files are tracked (`git ls-files`).
  * *Reported verified on this PC by the build agent; not re-run by the governance
    agent:* 6 of 6 tests pass with no window; a failing test gives exit code 1; the
    web build exports; in the built-in browser on 127.0.0.1 the page draws, shows the
    facts, no console errors, `licences.txt` is served, and a saved name was still
    there after a page reload. Web build before squeezing: `index.wasm` 39.5 MB,
    `index.pck` 12 KB. Load time shown locally about 1.2 s; that is a local server and
    says nothing about loading over the internet (DEC-088).
  * *Design point now tried:* GUT with no window on this Windows PC works
    (`TECHNICAL_DESIGN.md` listed it as "not verified").
  * *Differs from the approved design:* GUT's `-d` flag makes Godot wait for typing
    when a script fails, so `tools/run_tests.sh` leaves it out; the design's section
    7.1 command line shows `-d`. The design text should be changed to match (behaviour
    and text ship together, `CLAUDE.md`); that file is the documents agent's.
  * *Not verified:* sound (nobody has heard it); a real controller; a name kept after
    fully closing a browser (only a reload was tried); the GitHub build (started by
    the push, result not read); the link (GitHub Pages is not switched on: the
    owner's step); the Paathshala board; the squeezed download size; the first-load
    time over the internet. The colours on the step 0 page are placeholders for that
    page only.
  * *Step 0 stays incomplete until:* the owner switches Pages on; the GitHub build is
    green; the owner opens the link and ticks; the checks for REQ-PLAT-01, -02, -03,
    -07, -09, -11 and -12 are written (DEC-091).
* **2026-11-28, step 0 published.** Owner, typed in chat (`IDEATION.md`): *"Done,
  switched on"* (GitHub Pages). Reported by the build agent: GitHub reports Pages on;
  commit 6bc012a ran the recipe and GitHub run 46206253334 completed "success"
  (tests, build, publish); `index.html`, `index.wasm`, `index.pck` and `licences.txt`
  answer 200; the engine file arrives squeezed at 10.2 MB (39.5 MB before). Checked by
  the governance agent: the link https://rahijaingithub.github.io/KarmaDungeon/
  answered 200 on 2026-11-28.
  * *Opened in Claude's built-in browser on this PC:* the page draws, facts shown, no
    console errors. First load shown 11.0 s (target 20 s, DEC-088); a second load
    8.7 s (target 5 s). **Not a fair measure:** the pane was hidden, so it ran as a
    background page; its timings and its pictures a second (1 to 15) do not count.
    The owner's own browser is the real check.
  * *Step 0 still not done:* the owner opens the link and tries playtest items 55 to
    60 (the page, the facts, a name after fully closing the browser, sound,
    controller, Licences); item 61 (a failing test stops the GitHub publish) is not
    tried on GitHub.
  * *Watch W-01 (open):* the second-load time may miss DEC-088's 5 seconds (8.7 s
    seen, unfairly measured). To be measured in the owner's browser at step 0.
* **2026-12-05, step 0 checks.** Owner, chosen in chat (`IDEATION.md`): *"All
  worked"* for playtest items 55 to 60 on the live link (opens with nothing to
  install; facts show; a name kept after fully closing the browser; the sound plays;
  a controller button is named; the Licences link opens). Claude's reading, not
  confirmed: the controller was tried.
  * *Item 61, reported by the build agent:* a check-only branch with a deliberately
    failing test was pushed; GitHub run 47482777006: "Run every test" failed, "Make
    the web build" and the upload were skipped, the publish job was skipped, and the
    link kept serving the old page. The branch was deleted, never merged. So DEC-076 /
    REQ-PLAT-11, "nothing is published while a test fails", is seen working on GitHub.
    (REQ-PLAT-11's check line still says "On GitHub: not yet seen"; that file is the
    documents agent's.)
  * *Not given by the owner:* a second-load time (W-01 stays open), and the Paathshala
    board check with a photo of the facts, which is part of step 0's check in the
    approved design ("on this PC **and on the Paathshala's board or laptop**; photo
    of the facts").
  * *Judgement (governance agent):* step 0 meets every part of its definition except
    one: built; tests pass (GitHub run 46206253334); the link updated; the owner
    looked and ticked 55 to 60; item 61 seen; the checks for REQ-PLAT-01, -02, -03,
    -07, -09, -11 and -12 written. **The Paathshala board part is not done, so step 0
    stays incomplete.** It is not skipped: only the owner can skip it, and the owner's
    answer to checklist item op_board ("do at the Paathshala" or "skip") is not in
    yet.
  * *On the checklist, "Still open after build step 0 (5 December)", not answered:*
    op_tidy (Q46: Godot's built-in check, or with gdlint, or skip); op_freename
    (R-16); op_licences (keep the Licences line in the corner, or a strip below the
    game; DEC-079 says "under the game"); op_board (at the Paathshala, or skip; its
    note asks for the second-load time).
* **2026-12-05, the four open points** (typed by the owner in chat; nothing ticked;
  exact words in `IDEATION.md` and `CANONICAL_JOURNAL.md` §7).
  - **DEC-113 (closes Q46):** the code-check tool is Claude's to choose (*"You decide
    the tool to use. No need for my approval."*). Chosen: Godot's own check (37
    default warnings set to count as errors in `game/project.godot`;
    `tools/check_code.sh`; GitHub step "Check the code is tidy" before the tests).
    Checked by the governance agent: the script, the 37 warning lines and the GitHub
    step exist. Reported by the build agent, not re-run here: 4 files clean, exit 0; a
    file with an unused variable is caught, exit 1; tests still 6 of 6. Not yet seen on
    GitHub (next push). This gives Build Gate B5 its means; B5 stays open until the
    end of the build.
  - **DEC-114 (closes R-16):** a removed child with no Hall of Fame place frees the
    name.
  - **DEC-115:** the Licences link stays in the bottom-right corner (*"It can stay
    there"*; the corner is Claude's reading). Replaces "under the game" (DEC-079) for
    the web page; the newer word wins (DEC-023).
  - **op_board:** *"I accept rest of your suggestions and comment"*. Claude's reading,
    not confirmed: the board check and photo stay in step 0, done when the owner is
    next at the Paathshala. Not a skip.
* **2026-12-05, judgement on step 0 (governance agent):** not done. The only part left
  is the Paathshala board check with a photo of the facts. W-01 (second-load time)
  stays open.
* **2026-12-05, may step 1 start? (governance agent, a reading of the documents, not a
  new rule).** The charter's sequence rule is about phases (section 4: "A phase starts
  only when the one before it is complete"); Phase 3 is open. The approved design's
  build order (section 9) says: "This is an order, not a schedule", defines when a
  step is done, and says every step ends with the link updated and something the
  owner can tick. It does not say that a step may not start before the one before it
  is done. The owner said *"Approved, start building"* with step 0 first (DEC-112), and
  step 0 has been built and started first. So nothing written forbids starting step 1
  while step 0 waits only for the owner's board check. Claude's reading, not
  confirmed: "order" means the order in which steps are started and finished. Step 0
  stays open in `TASKS.md` until the board check is done, and step 1 cannot be called
  done in a way that hides that.
* **DEC-116 (owner, 2026-12-05, typed in chat):** *"Finish all steps and do not ask me
  again and again till you have created the complete game"*. Claude's reading, not
  confirmed: start step 1 now; build steps 1 to 15 in order without stopping to ask;
  where the documents do not settle a choice, make the plainest choice that keeps the
  approved design, log it here as "Claude's choice, owner to review", and carry on;
  what only the owner can do stays open and is listed at the end.
  * *Limit (governance agent):* this covers choices the documents leave open. It does
    not cover changing a point the approved build list or design already settles; such
    a change is a finding to be fixed in the code, or put to the owner.
* **2026-12-05, build step 1 (rules and data): built, not done.** Reported by the build
  agent, not re-run here: 101 automatic tests pass; the fight tester and the tests page
  go on the link once pushed. Not done until the owner has looked (DEC-091 definition
  of done, `TECHNICAL_DESIGN.md` section 9).
* **Claude's choices at build step 1, owner to review (DEC-116):**
  1. Equal energy when all moves are used = a tie. (REQ-FIGHT-10 says more energy
     wins and REQ-FIGHT-09 defines a tie only as both at 0; equal energy is not
     stated. The tie choice, restart or exit, then follows REQ-FIGHT-11.)
  2. The order of choices on the quiz screen is taken from the approved video's
     sample.
  3. "New best score!" also shows on a child's first finished run.
  4. Text keys ending `_claude` are Claude's button and heading labels that the
     approved words do not cover; each is for the owner to review.
  5. A static `Game` class replaces the `GameData` autoload named in
     `TECHNICAL_DESIGN.md` (the table of parts), because the tidy check (DEC-113)
     cannot see autoload names. The design text is to be changed with it (behaviour
     and text ship together, `CLAUDE.md`); that file is the documents agent's.
* **Finding F-01 (governance agent, 2026-12-05; High by DEC-023: an approved rule
  works differently from the design): the pop-up time-out.** Reported as a Claude
  choice: when the choose-4 pop-up times out, the tray is used as it stands (it starts
  as the last fight's four), with gaps filled per DEC-045. But the approved build list
  settles this: REQ-FIGHT-18, *"When time runs out the last fight's 4 moves are
  used"* (Summary §10, 2026-11-21; checklist 2026-11-22). The two differ when the child
  has changed the tray before time runs out. Under the limit of DEC-116 this is not a
  free choice. Either the code follows REQ-FIGHT-18, or the owner approves the change.
  Open; step 1 is not done while it is open.
  * **F-01 CLOSED 2026-12-05: fixed in code, in the same commit as step 1.**
    `game/rules/lineup_rules.gd` `timeout_lineup()` takes the last fight's four and
    ignores any tray edits (checked: it has no tray input), so it follows
    REQ-FIGHT-18 as written; the DEC-045 fill for gaps is unchanged. Tests:
    `test_req_fight_18_...` and two `test_req_fight_19_...` in
    `game/tests/test_lineups.gd` (present; results reported, not re-run here).
* **2026-12-05, build step 2 (thin slice): built, not done.** Reported by the build
  agent, not re-checked here: title page, player cards, new player, mode, starting
  moves, goal, the whole dungeon walkable (more than the slice: all 4 arms, 12 rooms,
  12 bridges), quiz, fights, bridges, saving after each room, fight and bridge, "Stop
  for now?", Continue. Seen working on this PC by Claude's autoplay tool (pictures);
  not yet on the web link. Not done until the owner looks (DEC-091).
* **Claude's choices at build step 2, owner to review (DEC-116):**
  1. The lamps stand in the hall, either side of their arm's door. *Flag (governance
     agent):* REQ-DUN-11 says "a lamp on its arm" (owner, 2026-11-18: *"On that arm,
     the lamp should glow."*); the exact spot is Claude's reading there. A lamp in the
     hall beside the arm's door may not read as "on the arm". For the owner to look
     at in particular. *Changed the same day:* the lamps now stand on their arm,
     just inside its door from the hall, one against each side wall.
  2. Where the quiz board and the puzzle arch stand in each dot room.
  3. A "Move lost" card also shows after a lost fight in standard mode; the approved
     caption ("Lost. One move is taken. Try again.", r5_words_fight) still shows.
     *Note:* the approved words give a lost fight only that caption; the card is
     approved for a wrong quiz answer (r5_words_quiz). On coming back after leaving a
     fight nothing is shown (DEC-105); the card must not show there. *Withdrawn the
     same day:* the card was removed; a lost fight shows only the approved caption.
  4. Walking back off the start of a bridge does not count as a try at it (the bridge
     bonus needs the "first attempt", REQ-BRIDGE-10).
  5. The controls move the cube relative to the camera.
  6. Running is 1.5 times the walking speed of the video sample; the sample has no run
     speed (DEC-068: speeds start from the video's numbers).
* **Built early, finished later:** parts of steps 5, 6, 7, 10 and 11 are in place in
  early form (the whole dungeon; bridges with the sample swing; all 14 move looks;
  start screens; the ending, end page and Hall of Fame). They are finished and checked
  at their own steps; none of those steps is done by this.
* **2026-12-05, all 16 build steps built and on the link** (reported by the build
  agent; commits checked present by the governance agent): 8fe8413 step 1; 8186210
  step 2 (steps 5, 6, 7, 8, 10, 11 and 13 were built in this commit and finished
  along the way); e6812c5 steps 3 and 4; 688d9d4 step 9; 13cc920 step 12; 6e1faee
  step 14 (the link now opens the game; the step pages are at `?dev`). A security
  check commit is still to come. **Checked by the governance agent on 2026-12-05:**
  GitHub reports both builds for 6e1faee ("Test, build and publish the web version"
  and "Windows exe and Mac version") completed "success"; the web builds for 13cc920
  and 688d9d4 did too.
  * *Step 15, the parts Claude can do, reported done:* 127 tests; the tidy check;
    the table check; the security check script on GitHub; the speed walk 60 of 60 on
    this PC; the exe starts; GitHub's Mac machine starts the Mac app. The rest of step
    15 is the owner's.
  * *No step is done* (DEC-091 definition): the owner has not looked at any step
    since step 0.
* **Claude's choices since step 2, owner to review (DEC-116):**
  1. The Mac bundle id is `org.jsot.karmadungeon`.
  2. The company name inside the exe is "Digamber Paathshala, JSOT" (from the credits
     line, DEC-042).
  3. The full sound set was made before the owner ticked any samples. This differs
     from the design (section 5.2, and build step 12: "Samples first for approval").
  4. The link opens the game; the step pages are behind `?dev`.
  5. The label "Esc: leave the puzzle".
  6. A wrong button in Rolling Sweets keeps the order pressed so far (REQ-PUZ-09 does
     not say).
  7. The kid-mode hint panel shows the hint words of both ways through a puzzle.
* **Finding F-02 (governance agent, 2026-12-05; Medium by DEC-023, a sound differs
  from what was approved): the lit-lamp karma tune.** Reported as a Claude choice: the
  tune is played slower (pitch 0.85) but not "brighter". The approved rule settles this:
  REQ-SND-09, *"once more, slower and brighter, when its lamp lights"* (DEC-102, "Use
  your suggestion"). Playing at pitch 0.85 also makes it lower, which is the opposite
  of brighter by Claude's reading. Under the limit of DEC-116 this is not a free
  choice: either the tune is made brighter as well, or the owner approves the change.
  Open.
  * **F-02 CLOSED 2026-12-05: fixed in code.** `tools/sound_gen/make_sounds.py` makes
    `karma_tune_1_lit.ogg` to `karma_tune_8_lit.ogg`: the same tune at a slower beat,
    an octave up, on bells (slower and brighter, REQ-SND-09); `game/core/main.gd`
    plays the `_lit` file when a lamp lights; no pitch trick. Checked by the
    governance agent: the generator line, the call in `main.gd` and 8 `_lit` entries
    in `sounds.json` exist; no 0.85 pitch is left in `main.gd`. Reported, not re-run:
    127 tests pass with `test_sounds.gd` updated. Not yet heard by the owner.
* **Claude's choices added 2026-12-05, owner to review (DEC-116).** This replaces
  "slower but not brighter" in the list above, which F-02 turned into a fix:
  8. The lit tunes have their own file names, `karma_tune_N_lit.ogg`.
  9. On-screen labels that no approved text covers ("Wind!", "The bridge flips!",
     "Rope bridge", "Esc: leave the puzzle", "Your four:", the counts panel, the
     end-page line labels, the profile card lines) live in `text.json` with keys
     ending `_claude` (44 such keys, counted 2026-12-05), for the owner to review.
* **Bug B-01, Critical, found by the owner 2026-12-05, fixed the same day.** Owner:
  *"The game opens in chrome but not on Brave."* Cause: `main.gd` asked the browser
  whether the link ends in `?dev` and compared the answer with true; the browser
  gives that answer back as a number, so the comparison failed with a script error
  and the game stopped before the title page (grey screen). Claude found the same
  grey screen in a fresh Chrome as well as a fresh Brave on this PC; why the
  owner's Chrome opened is not known (Claude's reading, not confirmed: it still
  held an older copy of the game from before the `?dev` line). Fix: the browser is
  asked for a word ("yes" or "no"). Why the tests missed it: they run the code
  outside a browser. New check on GitHub, before anything is published:
  `tools/checks/web_start_check.py` opens a test build in a fresh headless Chrome,
  plain link and `?dev`, and fails on any script error or if the first page never
  appears. Shown to fail on the old line and pass on the fix.
* **Load time seen while checking B-01 (2026-12-05), by Claude on this PC, not by a
  person.** Brave 1.100, live link, a fresh browser window driven by a script.
  First time (nothing stored): the page was too busy to answer for about 60
  seconds before the title page ran. Second time (same browser, files kept): busy
  until about 9 seconds, then one more pause of about 7 seconds at around 15
  seconds. The limit is 5 seconds on the second load (W-01), so this is likely
  over it. Claude's reading, not confirmed: most of the wait is the browser
  preparing the 3D drawing (shaders) and building the title picture, not the
  download (game files 39.5 MB and 2.7 MB). Not yet looked into or changed.
* **Load time worked on (2026-12-05, owner: *"Yes, speed it up"*).** Measured by
  Claude with a script on this PC (headless Brave, the game served from this PC,
  not by a person, not over the internet). Cause found: the browser prepares one
  drawing program for each kind of lit surface, about 2 to 3 seconds each the first
  time; 99 programs took 35 seconds. Changes, Claude's choices for the owner to
  review (DEC-116):
  1. Every lit surface shares one set of switches (a white texture laid on from all
     sides, and a glow set to black when off), so they share one program. The
     look-check pictures before and after differ by under 0.1%.
  2. The clear shine (clearcoat) on the cubes is removed: it doubled the time of
     every lit program. The cubes are a little less glossy.
  3. Mushroom caps are drawn in one batch per colour instead of a colour per copy.
  4. The speed watch (8.5) no longer counts a single stop of over a quarter of a
     second: that is the browser preparing a program, not a slow computer. Before,
     a fresh browser could step the look down, and keep it down, during its first
     start.
  Result, release build: first load smooth after about 19 seconds (was about 36 to
  44; limit 20, DEC-088); second load smooth after about 4.6 seconds (was about 7.5;
  limit 5). Two programs (about 5 seconds the first time) are built by the engine
  itself before the game starts and cannot be changed from the game's code. Still
  open: with shadows on, one more pause of about 5 seconds about 16 seconds after
  the title page first appears (Godot's own default surface for the shadow pass);
  the owner's own timing on the link (W-01).
* **Gap B-02, found by the owner 2026-12-05.** Owner: *"One question why the actual
  game visuals and design are so different from the actual gameplay videos you
  designed?"* Claude put frames of the approved video beside the game's own
  pictures: the owner is right. The video is darker with warm lamp light, purple
  brick walls, cubes with faces, and dark blue panels with gold edges, coloured quiz
  answers, move lists beside each fight and big words such as "Fight!". The game is
  pale and flat lilac, and its screens are plain. Why: the game was rebuilt from
  the written rules and numbers. The video's colours, lights and screen layouts
  were not carried across from the sample's own code, and the side-by-side check
  with the video that DEC-040 asks for was left to the owner (checklist item 4)
  instead of being done at each step. Claude's report that "the whole game is
  built" did not say this. Worked on 2026-12-05 and 06 (below); waiting for the
  owner (playtest item 115).
* **Matching the video (B-02), 2026-12-05, owner: *"Yes, match the video"*.** Claude's
  choices for the owner to review (DEC-116), each taken from the sample pages the
  video was made from:
  1. The look: dark navy background, soft fill light, warm lamp lights, ACES tone,
     and look C's grade (brightness 1.22, contrast 1.12) as in the video's own
     grading script. The sample's light strengths were divided by pi for Godot, and
     the fill light and colour boost were then tuned by eye against video frames
     (colour boost 0.85 here, not 1.4, because Godot's boost is stronger). Numbers in
     `data/palette.json` "look".
  2. Stone walls, floor slabs, plaster roofs and wood are the sample's own drawn
     pictures, made by `tools/art_gen/make_textures.py` (all artwork stays made
     from code).
  3. The eight lamps stand in the hall beside each arm's door, as in the video,
     instead of on the arm (the earlier spot was Claude's reading).
  4. Cube faces are the sample's drawn faces; karma cubes keep their eyes open. Only
     the dark karma cubes have the light outline (REQ-KARMA-03); the others had one
     before.
  5. The eight headgears are the video's, not Claude's earlier designs.
  6. The fight room and fight screen are the fight sample's side view: same stone
     room, rug, mushrooms and lanterns; the moves in a column on each side, red and
     green, "USED" when played, a star when boosted. The words on it are the
     video's (keys ending `_video` in `text.json`).
  7. The pillar the covered cube walks into (Combat section 3) is kept, made of the
     wall stone and set against the back wall.
  8. Every screen is redrawn from the sample pages behind the video, at 4/3 of the
     samples' 960 by 540 size, in colours measured from video frames: the ten start
     screens (shared drawing tools in `screens/screen_base.gd`), the walking HUD,
     small and big map, quiz, move cards, pre-fight box and message boxes, the
     puzzle rooms and bridge view, the ending, end page and Hall of Fame. Rules,
     timers, sounds, signals and controls are unchanged; keyboard, mouse and
     controller still reach every choice.
  9. New labels taken from the video are new text keys ending `_video`. **Approved
     words were never changed.** Where the video says something else, the approved
     words stay:

     | Where | Game keeps (approved) | Video says |
     |---|---|---|
     | Mode heading | Choose a mode | Choose how to play |
     | Search box | Search a name | Search by name |
     | Goal heading / button | Goal / Ready | Your goal / Let's go! |
     | Starting moves button | Done | Start |
     | Restart button | Start again | Restart from zero |
     | Move tile second line | Sheds up to 2 energy; Restores 3 energy | Sheds 2; Rests, restores 3 energy |
     | Pre-fight heading | Choose 4 moves for the fight | Choose 4 moves. At least one must be a shedding move. |
     | Pre-fight row / button | Your four: / Fight | Your moves for this fight / Fight! |
     | Kevalgyan meaning | Absolute Knowledge | Perfect knowledge |
     | Quiz prompt | Press Enter for the quiz | Press Enter to start the quiz |
     | End page heading | Moksha | Moksha! |
     | End score lines | Karmas defeated: n; Right quiz answers: n; Moves won in puzzles: n; Bridges crossed on the first try: n | Karmas defeated; Quiz answers; Puzzles solved; Bridges, first try |
  10. Things in the video left out, because a rule says otherwise: the quiz result
      inside the quiz card (the quiz closes after each answer); the pre-fight line
      "If time runs out, the moves in the row above are used" (a timeout uses the
      last fight's moves, REQ-FIGHT-18); "New" tags on move tiles (the game does not
      keep them); the "Up to 10 letters" note (names may have 12); the "Ready,
      name!" page (the goal page leads in); the Hall of Fame's combat time and date
      columns (the saves keep no date, and the best time may come from another
      run). New player stays one page for cube and name.
  11. Small additions that are not in the video, for the owner to keep or drop: a
      small Back button under the quiz card for the mouse; the end page's "Title
      page" button (as in the video) now goes to the title page; a "Falls: n" count
      on the bridge, for this visit only, not saved; the big map keeps the video
      style with a three-line legend (Karma, Defeated, Quiz + puzzle) instead of
      the old six lines; Push and Jelly show as already chosen on the starting
      moves page (they were the defaults); on Welcome back, Esc now also works
      after answering "No" to the restart question (it stopped working before).
  12. Speed: no new kind of lit surface was added (the title still uses one lit
      kind); puzzle lights were scaled by eye (0.24 of the sample's) with their
      own grade, and an overhead lamp stands in for the sample's spot light so the
      browser has no new light kind to prepare (W-01). First load of the test build
      in a fresh browser on this PC: smooth after about 14.7 seconds.
  13. Still different: the bridge view is its own small scene, not the real
      dungeon, so the buildings behind it differ; the Gunas in the close ending
      view are a little paler; mushrooms stand in other places; the font is the
      game's bold font, not the video's Segoe UI.
* **Start-screen fixes from the wide test, 2026-12-09, owner: *"Test it, rerun the
  game and see what all issues you in uncover"*.** Claude's choices for the owner to
  review (DEC-116). Why each was changed:
  1. Typing works at once. Since Godot 4.4 a typing box given the highlight by the
     keyboard or controller waited for Enter before taking letters, so a child typed
     and saw nothing. The name box and the search bar now take letters as soon as
     they have the highlight (`ScreenBase.type_on_focus`). A letter or digit typed
     while a cube card or a player card is highlighted goes into that page's box (the
     page says "Type on the keyboard"; the video shows a child typing in the search
     bar). Space still picks a card.
  2. Words under the title (headings, the "Arrow keys or controller" hints, the name
     page's last line) sit on the centred 1280 x 720 stage, so on a 4:3 screen
     (800 x 600), a tall window or a Chromebook they move with the cards instead of
     landing on them. Checked at 800x600, 1366x768, 1280x720, 1920x1080 (tester),
     2560x1080 and 1080x1920.
  3. A name too wide for a player card (12 wide letters, such as WWWWWWWWWWWW) is
     shown on two lines, cut at a space near the middle when there is one; the cube
     is drawn a little smaller and higher. The letters keep their size.
  4. On the letter board the controller's B erases the last letter, as on a
     console; with nothing typed B goes back. Before, B threw the typed name away.
     Esc on the keyboard is unchanged (Backspace erases).
  5. Esc or B on the Goal page goes back to the starting moves, with the two moves
     kept; a Back button is added for the mouse. Before, Esc or B started the game.
     No owner rule said otherwise; the approved controls say "Esc or B button to go
     back" (2026-11-22).
  6. The starting-moves page has a Back button, and Esc or B goes back to the mode
     page, with the mode chosen before highlighted. It had no way back. Going back
     and coming again starts the 20-second clock again.
  7. A search that finds nobody says so beside "New player": "No player has
     "{name}" in their name." (key `search_none_claude`; Claude's words, owner to
     approve). There were no approved or video words for it.
  Checks: `game/tests/test_start_fixes.gd` (9 tests); pictures in the scratchpad
  `fix10/start/`.
  New words (Claude's proposals, owner to approve):
  - search_none_claude: "No player has \"{name}\" in their name." (Claude's proposal,
    not approved; shown when a search finds nobody)
* **Saving at the big moments, 2026-12-09, owner: *"Test it, rerun the game and see
  what all issues you in uncover"*.** Claude's scenario test closed the game at every
  place and continued. Claude's fixes, for the owner to review (DEC-116):
  1. **A run with all eight karmas defeated could never finish (Critical).** The win
     is saved before the ending starts; a game closed between them came back with 8
     of 8 defeated, nothing left to fight and no way to Moksha. Now a run that has
     all eight defeated and is not finished goes straight on to Moksha and the
     ending, a moment after Continue (`RunState.needs_moksha`, `Main._resume_moments`).
     `Main._moksha` also refuses to run twice.
  2. **Closed during the Kevalgyan glow or message:** the run keeps `keval_seen`
     (false until "Carry on" is pressed). On Continue the glow and the message come
     again; the 200 points were given once and are not given again. Saves from
     before this field count as seen.
  3. **Closed during the ending or on the end page:** the run is finished and the best
     score kept (as before), and now the end page's facts are kept on the profile
     (`pending_end`) until a button on the end page is pressed. Choosing that player
     again shows the end page, then the Hall of Fame or the title page as usual.
  4. **A damaged settings.json** ("mute": "maybe") stopped the sound settings with a
     script error. Each setting is now kept only when it is the right kind of value
     (yes/no, a number from 0 to 1, a look level 0 to 2); otherwise its default
     (`SaveStore.clean_setting`).
  5. **Esc and B on the end page** now work as its Title page button, as How to play
     promises ("Go back: B"), but only after the score has counted up, so a child
     cannot skip the count by mistake.
  6. **The fight clock no longer counts while the game is not in front**: another
     window has the focus, or the browser tab is hidden. One frame adds at most 0.25
     s (`fight_clock_max_step`, `data/tuning.json`), so the time a hidden tab was
     away is not counted when it comes back. The pop-up's own 20-second clock is
     unchanged.
  7. **"New!" in the Hall of Fame** shows only for a real new best (`latest.new_best`),
     not when the run only tied the old best, which stays (REQ-SCORE-11).
  Not changed: a child whose best is outside the top ten does not see their own
  run in the Hall of Fame; REQ-END-05 asks for the top ten only. Owner to say if
  the child's own place should show below the ten.
* **The walking view after the second play test, 2026-12-09.** The owner asked Claude
  to "explore and test all possible scenarios". The world tester found 12 problems,
  and the fight and saving testers found 2 more. Claude's fixes, for the owner to
  review (DEC-116). New numbers are in `data/tuning.json` (source "claude") and
  `data/palette.json` "look". There is no new kind of surface or light (W-01: still 8
  kinds, `dev/count_materials.gd`), and no new words.
  1. **Keys follow the screen.** "Up" is now the way the picture looks when a press
     begins: the camera's own facing on the floor, with its side swing and the
     fight-door view included (`WorldView.view_yaw`). Before, it was the way the cube
     last went, so when the camera swung to the side, Right sent the cube into the
     screen. Holding a key still walks straight (9 Dec list, i_spin).
  2. **The camera no longer swings round when the cube walks toward the screen.** It
     follows only travel within 115° of the way it looks (`camera_follow_angle`).
     Down walks the cube toward the camera and shows its face.
  3. **Hall corners.** A karma lamp standing between the camera and the cube now
     counts in the hall too, and the camera may stand nearer a lamp (0.8 m; was 1.6
     from a passage only). In a corner it now looks from the hall's middle, between
     two lamps. A lamp, its star or an arm sign right by the camera hides
     (`prop_near` 1.3 m). Before, a lamp hid the cube, or a lamp, star or sign filled
     a third of the picture.
  4. **Quiz rooms.** The camera keeps clear of the five pillars and the board
     (`camera_props`); the crates are low and do not count. Standing at the quiz
     board or the puzzle corner, the camera looks from the room's middle out, so the
     board is seen face on (`board_view_reach` 1.6 m, the quiz prompt's reach). When
     there is no room behind the cube and it is standing still (not in a fight
     room), the camera may look from in front.
  5. **Bridges by mistake.** A crossing starts only when the push goes into the
     screen or to the side (`bridge_view_dot` 0.2), never when the cube backs into a
     bridge end. Together with item 2, a quiz room's bridge is no longer started by
     accident.
  6. **Esc and M on a rope bridge.** "Stop for now?" (REQ-CTRL-07, "during a run")
     and the big map (REQ-DUN-22) now open on a bridge too, and the bridge holds still
     under them. Stopping on a bridge counts as walking back off it: no try is used,
     and Continue puts the cube at the bridge end it started from.
  7. **Continue** puts the cube facing open floor with room behind it for the camera
     (`WorldView.view_facing`). Before, the saved facing was used as it was, so a cube
     saved facing a side wall came back staring at it.
  8. **The fight door** now shows both faces. The camera stands inside the room
     (never out in its doorway), lower (`door_view_height` 2.7 to 2.1), and as far
     back as the room allows, toward a corner if that is further (`door_view_back`
     3.0 to 3.4). The two cubes turn part way from each other toward the camera, by
     the fight's own side-view turn (`door_face_turn` 0.85, from fight.json
     `show.cube_turn`). Before, Mohaniya, Darshanavaraniya and Jnanavaraniya were
     seen from behind.
  9. **Landing in a fight room** the cube faces the karma, so it is in the picture.
     **After a won fight** the cube stands on its carpet facing the room's door, with
     the camera behind it in the room. Freed Gunas keep clear of the camera on their
     way in, not only where they end up. Before, the karma was cut off, the camera
     sat close above the cube, and a Guna flew past the lens.
  10. **Lanterns and halos up close.** Each lantern ball is now its own mesh, with the
      same surface, so it hides within 2.2 m of the camera (`lantern_near`). The soft
      halos hide within 4.5 m (`halo_near`). Before, they were big pale blobs.
  11. **Points tag.** "+25 points" and the puzzle's tag now pop up once the result
      box and move card are closed, on their own layer over every box. They shrink
      away instead of fading. Before, the tag sat behind the dimmed "Right!" box as a
      grey ghost and faded out as a dirty grey box.
  12. **Big map.** A quiz room's name sits under its light in two short lines, so it
      never crosses the slices that dim, and it runs into no arm or karma name. The
      cube's arrow is drawn beside a karma's dot, not on it.
  13. **Title page.** No door signs or room names behind the title page; they peeped
      out under the title sign. The inside walk starts at the hall's north door, past
      the two lamps beside it; walking up to them, a karma lamp filled the left of
      the title page.
* **Fight fixes from the scenario tests, 2026-12-09, owner: *"I want you explore and
  test all possible scenarios which can happen"*.** Claude's fight tester found these.
  Claude's choices for the owner to review (DEC-116):
  1. "Stop for now?" stops the whole round. While the box is open the fight view is
     paused (`process_mode` disabled; its boxes stay live), so the moves, words, waits
     and clock all wait. `MoveFx.wait` is now a tween bound to its node, which a pause
     stops; a SceneTree timer did not. Why: the round had played on under the box,
     the tie or win box had stacked on top of it, and the next round had taken the
     box's highlight, so Enter and A did nothing.
  2. Once a round has decided the fight, Esc or B does not open "Stop for now?"; the
     result comes as usual. Why: pressing Stop while a won round was still showing
     had counted the fight as left. In standard mode that took a move, the karma was
     not defeated, and the Guna card was never shown (reproduced on f88b368: held 6
     moves, then 5, no karma defeated; on the fix: all 6 kept, Jnanavaraniya
     defeated).
  3. The pre-fight pop-up can be left with Esc, B or a Back button (top left, the
     approved "Back" word), back to the dungeon with no fight and nothing lost; its
     20-second clock stops. Why: a child who pressed Enter by mistake was pulled into
     a fight after 20 seconds. No requirement covered leaving it.
  4. On a fight carpet with no Shedding move, the prompt itself says why, with the
     approved words ("You have no Shedding move." / "Win one in a quiz or puzzle
     room. Then come back."), and Enter starts nothing. Before, it said "Press Enter
     to fight", and the reason only showed after Enter.
  5. A defeated karma's "Press Enter to fight" goes as the fight ends
     (`WorldView.refresh_prompt()`). It had stayed through the Kevalgyan glow and card.
  6. Full energy dots are the side's colour made lighter until they stand clear of an
     empty dot: contrast at least 4.5 to 1 (Claude's choice, the WCAG level for small
     text). Empty dots are a little darker (#121a40). Why: Mohaniya's near-black full
     dots read as dark grey beside navy empty ones.
  7. The ending starts in the Central Hall at once, behind the fight's fade-out, and
     holds the hall for the 1.6 seconds the glide took, so its words keep their times.
     Why: "All eight lamps are lit." showed over the fight room's corner while the
     camera glided to the hall through the walls.
  Not changed:
  - The lost box's words (fight item 8): standard says "Lost. One move is taken. Try
    again." without naming the move, and both modes say "Try again" over a "Carry on"
    button. These are approved words; the owner may want the move named.
  - The cramped view back in the room after a fight (fight item 4) belongs to the
    world camera fixes.
  Checked by: game/tests/test_fight_stop.gd (7 tests) and builder's-tool runs before
  and after (Stop in a decided round, the pop-up's Esc, B and Back, the box during the
  opening and mid-round, Kevalgyan after a real win, the eighth win into the ending,
  Mohaniya's dots). The builder's tool gained `do foe_energy N [shed]`.
* **Fixes from the two final full plays, 2026-12-09, owner: *"Test it, rerun the game
  and see what all issues you in uncover"*.** Claude's choices for the owner to review
  (DEC-116). Why each was changed:
  1. **Bridges can be started again (Critical; the live link had it).** With the arrow
     keys or the D-pad, no bridge could be started from a corridor's side door or
     from inside a quiz room toward a fight room. Three causes, all fixed in
     `world/world_view.gd`:
     - A push to the side counted as "toward the camera" and was refused
       (`bridge_view_dot` 0.2 → -0.5: only a push toward the screen is refused, as
       play test 2 meant).
     - A cube stopped at a quiz room's rim, a little to one side of a bridge, is about
       1 m short of the bridge's end point, and the old check (0.75 m round that point)
       never saw it. A crossing now starts from a box in front of the bridge: up to
       `bridge_push_reach` 1.4 m before its end and `bridge_push_side` 1.2 m to either
       side (`WorldView.bridge_ahead`).
     - At walking speed the cube slid along the rim or the wall and out of reach
       before the 0.35 s hold ended. A push roughly toward a nearby bridge (more than
       60° toward it, not toward the screen) is now steered along the bridge and
       toward its middle line (`WorldView.steer_to_bridge`), so the cube lines itself
       up.
     The 0.35 s hold (i_rebridge) and the refusal of a push toward the screen (play
     test 2) are kept.
  2. **Hall corners.** With the cube beside a hall lamp, every camera line counted as
     blocked by that lamp, so the camera dropped onto the cube. A lamp (or a quiz-room
     thing) now counts only if it stands more than `camera_prop_skip` 0.35 m past the
     cube along the line. In the hall the camera stays straight behind only with
     `camera_room_ok_hall` 4.0 m of room; with less it may look from the hall's middle,
     which it prefers (`camera_hall_middle_bonus` 1.0) over side views that end in an
     arm's doorway.
  3. **Kevalgyan.** The message waits until the "+200 Kevalgyan" tag has gone, so the
     tag never sits on the yellow banner (`Hud.points` now says how long its tag
     stays).
  4. **Room names.** The big floating name of the room the cube is in is hidden; the
     place name shows top left. It was cut by the small map or a wall.
  5. **Big map.** A quiz room's name goes on the side of its light that no bridge
     leaves from the middle of (below where it can, else right, left, above); under
     the North-East room it had sat on its bridge and the East Arm. An arm's name
     moves aside when the cube's arrow is on it.
  6. **Signs to the quiz rooms.** The "Bridge to ... Quiz Room" sign over a corridor's
     side door is now flat on the wall over the door, in two halves turned toward the
     corridor's two ends, each seen from its own side only. Standing out in the
     corridor it read like the corridor's own name, and it was seen from inside the
     quiz room too. Numbers `side_sign_turn`, `side_sign_width`, `side_sign_in`,
     `side_sign_apart` in `data/palette.json` "look".
  7. **End page.** A hovered button looks highlighted, with dark words; the white
     hover words had sat on the pale highlight. Its buttons, like Esc and B, do
     nothing until the score has counted up, so A or Enter never skips it.
  8. **The cube in the ending** keeps its own colour: the eight Gunas' own lights are
     off in the ending, and a soft light from the camera's side (`ending_fill`) lights
     the cube's front. Without Kevalgyan it had looked dark red-brown in the close
     view. (After Kevalgyan the cube glows pale gold, as approved.)
  9. **Pre-fight pop-up.** The preview leaves room at the right for the karma's
     knock-back, so it is not cut. The first highlight is on a move not yet in the
     tray (A on a chosen one took it away), or on Fight when the tray is full.
  10. **After Continue in a fight room** the cube is on the carpet facing the room's
      door, with the camera about 3 m behind it, as after a won fight; it had come
      back low and right on the cube.
  11. **Quiz rooms.** After a quiz, a puzzle or a box, Enter or A is not heard by the
      world for `choose_after_resume` 0.6 s, so an A pressed to close "New move!" no
      longer re-opens the puzzle. A place saved on a puzzle pad or at a quiz board
      comes back at the room's middle on Continue.
  12. **Letter board.** Right from the space key goes round to the start of its row; it
      had jumped up to Z.
  Not changed, for the owner: the quiz help line "Arrows or mouse to choose. Enter or
  click to answer. Esc: leave" (`quiz_keys_video`, the video's words) and the prompts
  "Press Enter for the quiz / puzzle / to fight" (`enter_*_claude`, approved labels)
  name only keys; there is no approved line for the controller there. The door view
  and the landing in a quiz room are a little close in the small rooms; left as they
  are, as the room size sets them.
  Checks: `game/tests/test_final_play.gd` (every bridge end from four facings; every
  bridge end reached as a child steers to it; a corridor side door; hall corners; a
  lamp beside the cube), and pictures in the scratchpad `fix11/`.
  Added by Claude after the merge: a crossing started by a sideways push walked
  straight back off, because on a bridge left and right follow the screen and the key
  that started it points back once the bridge view shows. The side key held when a
  crossing begins now means forward until it is let go (`BridgeView.carried_side`,
  `tests/test_bridge_side_key.gd`). Checked in the game: holding Left at the East Arm's
  North-East door crosses to the quiz room with the +10 bonus. Still open: a key held
  on after landing walks the cube on toward the puzzle corner, where crates crowd the
  view.
* **Fixes from the third wide test, 2026-12-09, owner: *"Keep testing first. All
  scenarios and paths."*** Claude's choices for the owner to review (DEC-116). Why each
  was changed:
  1. The speed watch no longer lowers the look for good after one busy moment. It
     still steps down under 45 pictures a second for 3 seconds (REQ-PERF-03). It does
     not count for 2.5 seconds after each fade or screen change, while new kinds of
     picture are prepared. After 30 seconds of steady speed (57 or more) at a lowered
     look, it tries one level up. If that level is slow again within 20 seconds, it stays
     down for the rest of the sitting, so it never flickers. The level is still kept
     for the computer, so a slow computer starts low, but each start can climb back.
     Before, a virus scan or another program running once left a Paathshala PC on the
     Low look for ever, with no setting to undo it (DEC-089 allows no setting). Raising
     the look again brings back lamp lights and mist (`Look.apply` keeps the first
     values). Numbers in `data/tuning.json` (`speed_*`). This replaces the design text
     "never steps back up in the same sitting" (TECHNICAL_DESIGN 8.5, playtest 80),
     which was Claude's.
  2. Back in the world after a quiz, a fight's box, a bridge or any box, a walking key
     still held from before is ignored until it is let go (`WorldView.walk_held`).
     A held key had carried the cube into the quiz board (which then filled the
     screen), behind the karma after a lost fight, and into the crate corner after a
     bridge.
  3. The walking camera keeps off a karma cube as it does off lamps and pillars, and
     the camera's own spot is pushed out from pillars and karma cubes
     (`keep_off_props`; `palette.json` camera_props "karma" [0.7, 1.3]). The big name
     of the room the camera stands in is hidden as well as the cube's room's
     ("Jnanavaraniya Ro" had shown cut by the wall).
  4. With the faster cube after Kevalgyan the camera follows faster (its easing scales
     with the cube's speed), Gunas keep 2.2 m from the camera (was 1.8), and a Guna
     between the camera and the cube is lifted above the line to the cube's head
     (`guna_line_clear` 0.8 m).
  5. The points tag ("+25 points") shrinks to nothing instead of fading; half faded,
     its yellow over the night sky read as a dirty olive box.
  6. The fight clock reads from the window every frame whether the game is in front
     (minimised or another window or tab focused stops it). Going full screen had sent
     a focus-out with no focus-in after it, so the clock stayed stopped; a fight begun
     with the window in the background also started as "in front".
  7. The desktop window cannot be made smaller than 800 x 450 (`window_min_size`); at
     640 x 360 the card words were a few pixels high. The web version is sized by the
     browser and is not changed.
  8. The Settings sliders show their empty part: a lighter track with an edge (it was
     the panel's own colour, 1.03 to 1).
  9. Fight move cards: the "SHEDDING MOVE" / "SHIELDING MOVE" label is bigger (13, was
     11) and bold, every word on a card has a dark edge, and a shape mark in the card's
     corner tells the kinds apart without colour: a point for Shedding, a shield for
     Shielding. For a red-green colour-blind child the red and green cards look the
     same olive. The video's card colours are kept.
  10. The pre-fight pop-up's Fight button does nothing for 0.6 seconds after the pop-up
      opens (`choose_after_resume`), so a child mashing Enter after "Carry on" does not
      go straight back into the same fight.
  11. The desktop game (exe and Mac) keeps its saves in a folder named "Karma Dungeon"
      (`config/use_custom_user_dir`), not under "Godot\app_userdata". On the first start
      the saves are copied over from the old place (`SaveStore.move_old_saves`; the old
      files stay as they are), so no child loses a player. The web version's saves are
      not moved.
  Not changed, for the owner: Standard bridges after Kevalgyan (a steady walk flips
  every bridge, from the faster cube rule meeting the wind); the fight clock keeps
  counting while a child leaves a fight untouched; the Sky and Lilac cube colours look
  alike to red-green colour-blind children (owner-approved colours, REQ-START-12).
  Checks: `game/tests/test_wide_test3.gd`; pictures in the scratchpad `fix12/`.
* **Web fixes from the deep web test, 2026-12-09, owner: *"Keep testing first. All
  scenarios and paths."*** Claude's choices for the owner to review (DEC-116). Why each:
  1. Two tabs of the game wiped each other's new players: the browser keeps the game's
     files as one copy per tab, and the last tab to save removed what the other had
     added. Now one tab saves. The first tab open owns the saves and says so every second
     in the browser's local storage; a tab opened while another owns them writes nothing
     and shows "Karma Dungeon is open in another tab or window. Close the other one, then
     press Try again, so no player is lost." with "Try again" (reloads the page). A tab
     that lost its place to a newer one (its heartbeat was held back while hidden) also
     stops writing and shows the same box. Reloading a tab keeps its place (the owner
     mark is freed when the page goes). The exe and Mac version are not touched
     (`core/web_guard.gd`, checks in `SafeFile.write_json`, `SaveStore`).
  2. A save the browser did not keep was silent, and the Stop box still said "Your game
     is saved". The guard listens for the engine's "Failed to save IDB file system" line;
     the child is told once ("This browser did not keep the save. Keep this page open,
     and ask a grown-up to check the browser's settings.", button "Carry on"), and the
     Stop box then says "This browser did not keep the save. If you stop now, this run
     may be lost." instead of "Your game is saved…".
  3. The 4:3 title: not changed. At 800 x 600 the top view shows the whole dungeon; the
     tester's picture was taken during the tilt down, when the view is closer on every
     screen shape.
  6. Typed names in small letters: not changed. REQ-START-26 (DEC-110, approved): "Small
     letters are allowed in a name and shown as typed." The game keeps the letters as
     typed; the tester's tool sent small letters. The letter board offers capitals.
  7. During a run, leaving the page (the browser's Back button, closing the tab) makes
     the browser ask first. The browser shows its own words; a page cannot choose them.
     Only on the web, only while the dungeon is on screen.
  8. Build step 0 (`?dev`) has a Back button, and Esc goes back to the build-step list.
  Left for the owner (not changed): a phone in portrait shows everything tiny (phones are
  not a target); touch works on menus but cannot walk the cube (no touch rule exists;
  the owner once asked about Chromebooks); playing offline works until the browser's
  copy of the game expires (about 10 minutes, GitHub's setting).
  New words (Claude's proposals, owner to approve):
  - web_other_tab_claude: "Karma Dungeon is open in another tab or window. Close the
    other one, then press Try again, so no player is lost."
  - web_save_failed_claude: "This browser did not keep the save. Keep this page open,
    and ask a grown-up to check the browser's settings."
  - stop_text_unsaved_claude: "This browser did not keep the save. If you stop now,
    this run may be lost."
  Checks: `game/tests/test_web_guard.gd` (5 tests); a debug web build in headless Brave
  (muted) with two tabs: the second tab was blocked and showed the box, the first stayed
  the owner, and after the first closed, Try again made the second the owner; with the
  browser's copy closed, a settings save failed and the box showed.
* **Fixes from the fourth test round, 2026-12-09, owner: *"Keep testing"*.** Claude's
  choices for the owner to review (DEC-116). Found by a careful code read, the odd-input
  test and the old-and-broken-saves test. Why each was changed:
  1. The walking camera comes back after a tie. After a tie, "Try again" then Back on
     the pre-fight pop-up left the hidden title page's camera on screen: a still
     corridor with no cube. One helper, `Main.restore_world_view()`, now puts the world,
     the HUD, the walking camera and the door prompt back after every fight, puzzle,
     quiz, bridge and pop-up. On a tie's "Try again" the world can also walk again if
     the fight cannot start.
  2. One damaged field no longer hides players. A list, a word or nothing where a
     number or yes/no belongs (for example `"made_order": {}`, `"combat_seconds": [1]`,
     `"kevalgyan": "maybe"`) had stopped that file loading, and then every player on
     the computer. Every field is now read through `SaveRead`, which checks its kind and
     falls back to the default. A saved place that is not two numbers is dropped, and
     the cube starts in the Central Hall. Only a file that cannot be read at all is
     set aside as ".bad", as before; the others still load.
  3. Player names in files: a name that is not text is unreadable (it showed "<null>"),
     and a whole number shows as its digits ("123", not "123.0").
  4. Player ids: the file's own name is now the player's id. Two files with the same id
     inside had shown one player only, and an id such as "../../escape" made the game
     write outside its folder. A file name keeps only letters, digits, _ and -.
  5. The meta.json counter: a damaged or lost counter is rebuilt from the players' own
     order, so a new player is never ranked level with an old one. A last player that
     is not text no longer gives a script error.
  6. A box from outside the fight (the web save warnings) keeps the highlight: the
     fight had pulled it back to a move every frame, so Enter played a move under the
     box. While such a box is open, the number keys and Esc are left to it too.
  7. Names typed with letters a name cannot hold (é, Hindi, Gujarati, emoji): the
     letters are still left out (REQ-START-26, the owner's rule "A to Z, 0 to 9 and
     space"), and the child is now told which letters a name can use. New words,
     Claude's, owner to approve: `name_letters_claude`.
  8. The big map closes once when two keys come in the same frame (Esc and Enter):
     the second close had freed the map again, a script error.
  9. With many players, the highlighted card keeps clear of the side arrows (the
     right arrow had covered the last card's rings).
  Checks: `game/tests/test_round4_fixes.gd` (13 tests); 242 tests pass.
  New words (Claude's proposals, owner to approve):
  - name_letters_claude: "A name can use the letters A to Z, the numbers 0 to 9 and spaces." (Claude's proposal, not approved; shown when a typed letter is left out)
* **The keyboard and controller never go dead, 2026-12-09, owner: *"Keep testing"*.** A
  random-input test (32 runs, about 27,000 inputs, no crash) found that keys pressed while
  a page changes could leave nothing highlighted, so arrows, Enter, A and B did nothing
  until the mouse was used (High). Cause, proven by a frame log: a finished page stays
  in the tree until the end of the frame and took the highlight back for its search or
  name box. Now a page takes no keys from the moment it finishes (`ScreenBase.muted`),
  and if nothing is highlighted, an arrow, Enter, Space or a controller button gives
  the highlight to the page's first button (`ScreenBase.FocusKeeper`). Checks:
  `tests/test_focus_keeper.gd` (3 tests). The map-close error the same test found was
  fixed in the round-4 fixes.
* **Fixes from the fifth test round (long play and endings), 2026-12-09, owner: *"Keep testing"*.**
  Claude's choices for the owner to review (DEC-116). Found by playing five full runs
  back to back in one open game (Kid and Standard, four children, one child twice),
  closing the game in the middle of the ending and after the last win, a run with a
  ten-hour combat clock, and twelve players. No memory or object build-up was found:
  after each run the title page had the same 743 nodes and about 3,530 objects, and
  every save stayed under 1 KB. Why each was changed:
  1. The walking camera no longer slows the game near bridges, in the quiz rooms and
     in the hall's corners. Where the room behind the cube is short, the camera tried
     up to twelve views each step and checked every hall lamp and quiz-room thing at
     every point of each; this took up to 50 ms a step, and the picture fell to a few
     frames a second at the bridge ends and on landing in a quiz room. It now checks
     only the lamps and things near the cube, and remembers its answers while the
     cube stands still. The views it chooses are the same (a test compares them).
     On this PC those places went from 1 to 5 to 60 frames a second.
  2. "Falls" on the bridge counts this run's falls. It counted every fall on that
     bridge since the game was opened, so the next child, or a new run, saw the last
     child's falls; after closing the game it started again at 0. The falls are now
     kept in the run and saved with it.
  3. The Kevalgyan music layer stays on. It stopped at the first new track (a fight,
     an arm's music, a puzzle) and never came back, and it was gone when a run past
     Kevalgyan was opened again. The sound rule says "Layer added to every track after
     Kevalgyan" (SOUND_DRAFT.md). It now plays over every track of that run, and is off
     on the title page and in the ending (Claude's reading: the ending has its own
     music; owner to confirm).
  4. A move card with a Guna boost fits its three lines. Late in a run a long Guna
     name ("Avagahanatva", "Agurulaghutva") ran over the card's top edge and under the
     corner mark. The lines are a little smaller and a long name shrinks to fit; long
     move names ("Shape-Shift", "Hot and Cold") also shrink a little to keep clear of
     the mark.
  Checked and fine: all five runs reached the ending, end page, Hall of Fame and title;
  each new run started clean (no glow, lamps, Gunas, clock or bonus left over); a game
  closed in the middle of the ending shows the end page next time; a game closed after
  the last win plays the ending on Continue; a child who finishes twice is listed once
  in each mode with the best; a clock of 66:40 or 600:00 fits the fight bar, the HUD
  and the end page.
  Checks: `game/tests/test_long_play.gd` (7 tests); 252 tests pass.
* **Fixes from the fifth test round (sound), 2026-12-09, owner: *"Keep testing"*.**
  The owner then said "You can now resume using sound and music", so this round
  tested sound again. Claude's choices for the owner to review (DEC-116). Found by
  playing every music change with the builder's tool printing each sound, the live
  web link in Chrome with sound on, settings kept over a restart, and a copy of the
  game with seven sound files taken out. Why each was changed:
  1. The quiz music never played. `music_quiz.ogg` is on the approved list (Sound §2,
     "Quiz view") but no code asked for it; the walking music played on under the
     quiz. It now plays while the quiz is open; the walking music comes back after.
  2. The music after a puzzle or a fight was the Central Hall's, even in an arm's
     quiz room or fight room, until the cube walked back into the corridor. Now the
     music after a puzzle, a fight, a quiz or a pop-up is the one of where the cube
     stands: the hall's in the hall, the arm's in the arm's corridor, quiz room and
     fight rooms. A run opened again in an arm starts with that arm's music.
  3. The Kevalgyan layer stopped for good at the first change of music (a fight, a
     puzzle, walking from an arm to the hall), and never came back when the run was
     opened again. REQ-SND-06: "After Kevalgyan the same music carries on with the
     bright Kevalgyan layer on top." It now stays on every dungeon track (hall, arms,
     quiz, puzzle, fight) for the rest of that run, also after the game is closed and
     opened. Claude's reading, not confirmed: the title, the ending and the result
     page are not "the dungeon" and have no layer (see the question below).
  4. The layer could start past its own end: a track longer than the layer (the
     South Arm's, 19.2 s against 17.6 s) asked for a place the layer does not have.
     It now starts at the same point within its own length.
  5. "Stop for now?" on a rope bridge, then Stop: the title music, and every track
     after it, stayed at the bridge's lowered volume (35%) until another bridge was
     crossed to the end. Leaving the dungeon now always brings the music back up.
  6. The "hold to remove a player" tone (20 seconds long) did not stop when the
     button was let go, as Sound §5 says it should ("a soft rising tone that stops
     if the button is let go"); each new press added one more on top. It now stops
     when let go and when the page is left.
  7. The countdown tick also played in the last five seconds of the hold-to-remove
     ring, on top of its rising tone. Sound §3 and §5 give the tick to the two
     choosing rings only (starting moves, pre-fight pop-up); it now plays only there.
  8. The bridge creak was always equally loud. Sound §3: "The bridge leans; louder as
     it leans further." Its loudness now follows the lean (no new number: as loud as
     the lean is far, from the existing 0.4 start).
  9. Eight sounds at once was the most; a ninth was dropped. Now the sound nearest its
     end is cut instead, so a new sound is always heard; the same sound asked for
     twice at once plays once, never at double loudness.
  10. With a music file missing, the walking view asked for it, and looked for the
      file, every frame. It is now looked for once (REQ-SND-01 still holds: silence).
  11. On the web, the music had a small gap each time it started over (Chrome
      showed each track starting again about 0.03 to 0.05 s after it ended, not on
      the beat). The music files are now marked as looping when imported (all but
      the ending), so the browser can loop them without a gap ("Music loops without
      a gap", Sound §1). Checked on the live link, 10 Dec: the music is now marked
      to loop, but Godot's web player still starts it over when it ends (its own
      way of looping on the web), so a gap of about 0.03 s stays at each loop.
      Removing it would mean a different web sound player; not done (a risk to
      the web sound, which works today).
  Checked and fine: the web title page is silent until the first key or click
  (REQ-SND-12); after it, menu sounds keep playing on the web, none dropped after
  eight; Settings sliders and mute work at once and are kept after a restart; with
  seven sound files taken out (the hall, Kevalgyan and quiz music, the fight-win,
  menu, Kevalgyan and view-change sounds) a full path plays with no error; mashing
  300 keys in a fight gave no pile-up of sounds.
  Checks: `game/tests/test_sound_rules.gd` (10 tests); the builder's tool now has
  `do audio` (prints what is playing) and `do call` steps.
  Questions for the owner (not changed):
  - When the game window is minimised or another window is in front, the music
    plays on (the fight clock stops). Keep it, or quiet the music while the game is
    not in front?
  - The Kevalgyan layer: should it also play over the title, the ending and the
    result page music? It now plays only in the dungeon.
  - The result music (end of game page and Hall of Fame) is 4 seconds long and
    repeats while the page is open. Keep it repeating, or play it once?
* **Fixes from the fifth test round (close and come back), 2026-12-09, owner: *"Keep testing"*.**
  Claude's choices for the owner to review (DEC-116). The game was ended at every
  kind of moment, by a hard kill (as a crash or Task Manager does) and by a clean
  close, then started again on the same saves: the title, the mode page, walking, a
  quiz question and its answer, a puzzle mid-way and just solved, a rope bridge
  mid-way and mid-fall, the pre-fight pop-up, a fight waiting, mid-move, during the
  win show, the box after it, the defeat show, the Kevalgyan glow and message, the
  ending, the end page; plus a full disk. The web version was reloaded just after a
  run started and later. What held: a win, a lost move, points, Kevalgyan and Moksha
  are each counted once; a run never got stuck; the end page and the Kevalgyan
  message come back if they were cut off. Why each was changed:
  1. A rope bridge fall: the try is saved the moment the cube flips. The fall takes
     about a second and a half to show, and closing the game in that time handed the
     first try back, bonus and all (TECHNICAL_DESIGN.md 4.3 says closing must not).
     Stopping mid-bridge with the Stop box, or closing before a flip, still uses no
     try, as before.
  2. A crossed bridge and its bonus are saved at once, not after the fade.
  3. A save cut between its two renames: the newest whole copy (".new") is read
     first. Before, the game came back one save older, so a won fight in standard
     mode could even be counted as a loss (its "fight open" mark was in the older
     save), and a brand-new player's first save could vanish. A ".new" cut short
     does not read as whole JSON and is passed over, and is not reported as a
     damaged player.
  4. A player half-removed (the game closed between keeping their Hall of Fame place
     and deleting their file) is listed once, not twice.
  5. Closing the window (X or Alt+F4) while walking saves the cube's place first, so
     it comes back where the child stopped, not at the last room. Not during a fight,
     puzzle or bridge, whose rules for closing stay as they were.
  6. The exe and Mac version now say when the computer did not keep a save (a full
     disk, a locked folder): one box, once; the Stop box no longer says "Your game is
     saved"; no "saved" sound is played for it. A later save that works puts the
     usual words back. The web version already had this (WebGuard).
  Not changed, by the rules: a hard kill during a fight counts as lost in standard
  mode and loses nothing in kid mode (DEC-080, DEC-086, DEC-105); a puzzle closed
  mid-way starts again; walking since the last save is lost on a hard kill.
  Merging the round-5 fixes (10 Dec): the fall is now counted only at the flip, not
  again when the bridge ends; with both fixes in, "Falls" had gone up by two per fall.
  Checked in game: two falls save as 2.
  Checks: `game/tests/test_close_anywhere.gd` (8 tests); 253 tests pass.
  New words (Claude's proposals, owner to approve):
  - pc_save_failed_claude: "This computer did not keep the save. Ask a grown-up to check that the computer has free space." (Claude's proposal, not approved; shown once when the exe or Mac version could not save)
  - stop_text_unsaved_pc_claude: "This computer did not keep the save. If you stop now, this run may be lost." (Claude's proposal, not approved; the Stop box after such a save)
* **Fixes from the fifth test round (camera, window, held keys), 2026-12-09, owner: *"Keep testing"*.**
  Claude's choices for the owner to review (DEC-116). Found by putting the cube at
  every bridge end in every way (crossed, fell, walked back: 72 places), at every
  fight carpet, quiz board, puzzle corner and hall corner, by walking the corridors
  with keys held, and by showing every page at 800 x 450, 1280 x 720, 1920 x 1080,
  4:3, a very wide and a tall window, with full screen, minimise and restore. Why each
  was changed:
  1. Coming off a bridge into a quiz room, the camera stood right on the cube (1.8 m
     behind it), with the crates filling one side. A quiz room is an open round floor,
     so the camera may now stand out over the bridge the cube came off: it stands
     5.5 m back and shows the whole room ahead.
  2. Coming off a bridge into a fight room, the camera stood in the doorway: the wall
     filled a third of the picture and the karma was cut off at the edge. The cube now
     lands one step further in, at the edge of the carpet, so the side view of both
     cubes shows (the fight door view), with the "Press Enter to fight" words.
  3. Inside a fight room, its own name sign over the door ("Mohaniya Room") showed
     through the doorway, cut off by the door frame. A fight room's door signs are
     now not shown from inside that room; from the corridor and the bridge they show
     as before.
  4. Pressing right or left in a corridor turned the camera to look at the side
     wall, so the child saw only a wall. The camera now turns to follow the cube only
     where there are 3 m of floor ahead (was 2 m; a corridor is 3 m wide, so from one
     side wall the other is 2.6 m away).
  5. In a picture narrower than 16:9 (a 4:3 screen, an older 5:4 school monitor, a
     browser window made narrow, a tall window) the 3D views were cut at the sides:
     the walking cube filled the picture, and a bridge's far end or the karma in a
     fight could be cut off. Every game camera now keeps the 16:9 width of view and
     shows more above and below instead. Wider pictures are unchanged.
  6. In a very wide window, the bridge's lean bar sat in the middle of the picture.
     It is now top right, as in the bridge sample.
  7. The open point from round 4, "a key held when landing from a bridge walks the
     cube on": checked again in the game (Left held across the north-east bridge and
     after landing: the cube stays still until the key is let go, then walks the
     screen's way). Nothing to change; a test now keeps it so.
  Checked and fine: minimising during a fight stops the fight clock; minimising on a
  bridge, nothing happens; full screen and back; every page at 800 x 450 and
  1920 x 1080 has no cut or overlapping words.
  Not changed (owner questions): there is no full-screen key (F11 or Alt+Enter), only
  the "Full screen" box on the title page; at the puzzle corner the cube stands among
  the crates, so right on the spot a crate covers part of the cube (the crates stand
  as in the approved video).
  Checks: `game/tests/test_round5_camera.gd` (9 tests).
* **The owner's controller, the full screen box and a log book, 2026-12-18, owner:
  *"Pressing Full Screen button from controller is not working"*, *"Your controller
  keys don't map with Path to moksha actions"* and *"I suggest, you create a log book
  ..."*.** Claude's choices for the owner to review (DEC-116). Why each was changed:
  1. The owner's Retro-bit Controller now has the buttons it has in Path to Moksha.
     Path to Moksha keeps a map saved for this controller (version 2,
     `data/controller_map.json`, 2026-08-22): button 0 jumps and chooses, buttons 1
     and 5 choose ("Interact / Open Box"), buttons 9 and 10 go back. Here button 1 went
     back, so the button the owner knows as "choose" took them back a page. On a
     Retro-bit, 0, 1 and 5 now choose and 9 and 10 go back; the D-pad and stick walk
     as before; map (4), menu (6) and run (right trigger) stay, as Path to Moksha has
     no such buttons. Every other controller keeps the approved buttons (A chooses,
     B goes back). The Retro-bit is found by its name ("pads" in
     `data/controls.json`); a controller plugged in later is checked too.
     Claude's reading, not confirmed: Godot numbers this controller's buttons as Path
     to Moksha did (both have the D-pad at 11 to 14). On the web the browser may number
     them differently; the log book will show it.
  2. The full screen box tells the truth. A web browser allows full screen only right
     after a key or a click, never after a controller button (a browser rule, not the
     game's). The box was ticked but nothing happened. Now, when full screen is
     refused, the box unticks and a line under it says what works; leaving full screen
     with Esc unticks it too. On the exe, the controller works as before.
  3. A log book for test play. It is off for children; it is on with `?log` at the end
     of the web link, or `--log` after the exe's name. It writes every key, button,
     stick push and click with the time, what the game takes it as (or "nothing"),
     where the player was (page, box, dungeon room and spot), what was highlighted, what
     changed a moment later, and a small screenshot (at most two a second). F9 saves it
     as one page: downloaded on the web, opened on the exe (also kept when the exe is
     closed). The last three plays are kept on the computer, nothing online.
  Checks: `game/tests/test_pad_and_log.gd` (6 tests); 284 tests pass.
  New words (Claude's proposals, owner to approve):
  - full_screen_web_claude: "On the web, full screen needs the keyboard or mouse: press Enter, click here, or press F11." (Claude's proposal, not approved; under the title page's full screen box when the browser said no)
  - log_on_claude: "Log book on. F9 saves it." (Claude's proposal, not approved; test play only)
  - log_saved_claude: "Log book saved." (Claude's proposal, not approved; test play only)
* **Puzzle time, camera, walls, Gunas and Siddhashila, 2026-12-18, owner's test of the
  link.** Why each was changed:
  1. Closing Gates (the Antaraya and Ayu room) has twice the time: the sand timer is 9
     seconds, so the gates shut at 3, 6 and 9 seconds (owner: *"Antaray and Ayu Karma
     puzzle has very less time. I think increase the time factor of 2."*; it was 4.5 in
     the approved sample). Claude's note: with 9 seconds a child can also walk straight
     through the soft sand and be in time, so the sand no longer forces the firm path.
     Making the sand slower as well would keep that; owner to say. Owner, 2026-12-19:
     *"Yes make sand slower"*. Soft sand now takes 1.72 seconds a square (0.86 in the
     sample). Why 1.72: it is the owner's same factor of 2, so the puzzle keeps the
     sample's balance. Walking straight through the first sand reaches the first gate
     at about 3.5 seconds, after it shuts at 3; the firm path reaches the finish at about
     3.6 seconds. Kid-mode slower sand (0.75) still lets the straight path through, as
     in the sample.
  2. The walking camera gets behind the cube sooner and stands back more (owner:
     *"Camera is slow. It is too close to cube many times and do not quickly change
     itself to get behind cube at a distance"*). Claude's choices: it turns twice as
     fast (turn_rate 6.4; 3.2 in the sample) and eases into a side look twice as fast;
     walking on toward the screen for 0.3 seconds brings it round behind the cube (a
     short step toward the screen still does not, as play test 2 asked; not in quiz
     rooms, where it would look at a bridge); with less than 3.2 m behind the cube
     (was 2.4) it looks from the side with more room. Over the whole dungeon the camera
     stands closer than 2 m in 6% of places, from 10%.
  3. The cube's body stays out of the walls (owner: *"Cube gets merged with walls."*).
     The walls are 0.34 m thick on the floor's edge and the cube 1.22 m wide, but the
     cube's middle could come within 0.42 m of the edge, so a third of a metre of cube
     went into the wall. Its middle now keeps 0.8 m from a wall (cube_wall_reach), except
     right by a door, so doors and bridge ends work as before; a cube put down nearer can
     always walk away. Quiz rooms have no walls and are unchanged.
  4. A circling Guna glides over the line from the camera to the cube (owner: *"The guna
     balls circling the cube stutters when while circling it comens between the player
     and cube"*). It was shoved up out of that line, and fell back the next step, so it
     jerked; now it rises smoothly as it comes in front and comes down after.
  5. One dot at Siddhashila (owner: *"Why the siddhshila has two dots. It should have
     only one dot. This dot should appear when cube attains moksha and become a white
     light dot which rise up and sits at siddshila"*). A glowing ball sat in the crescent
     from the start, and at the ending the soul came to rest beside it. That ball is
     gone; the soul released at Moksha is now a white light (it was warm gold) that rises
     and rests in the crescent, the only one. The three gold dots below the crescent
     stay. Claude's note: the small Siddhashila marks on the pages (title, map, goal
     page) still draw the dot above the crescent, as the symbol; owner to say.
  Checks: `game/tests/test_owner_1218.gd` (7 tests); 291 tests pass.
* **The owner's controller, set button by button, 2026-12-20.** Owner: *"Why my
  cotroller is not working"*, then a photo and *"red and green is used for action in
  path to moksha ... Blue was used as jump ... Four keys of grey colour, yellow colour
  and joystick. I want all of them to move the option and make player walk"* and
  *"Skip L and R and use red button only for going back in the options"*. Why it did
  not work: the web browser sees this controller as "Controller (Dinput) (Vendor: 2563
  Product: 0575)", not "Retro-bit", gives raw button numbers, and gives the D-pad as
  one dial (axis 9), which nothing read. The 18 December map was also built on Path to
  Moksha's numbers, which are the exe's, not the browser's. What changed: the owner
  pressed each button on this PC while Claude recorded the numbers; `data/controls.json`
  "pads" now has the exe numbers ("actions") and the browser numbers ("actions_web"),
  and on the web the dial is turned into D-pad presses (`Controls.hat_events`). Blue A
  and green B choose; red START goes back and opens the stop box (as Escape does); the
  D-pad, the four C buttons and the stick walk and move through options; L, R and Z do
  nothing; the map stays on the M key for this controller (Claude's choice: C right is
  the map button's number on the exe, and the owner named no map button). Other
  controllers also move through options with whatever walks. Not verified: the exe
  numbers come from Godot's controller list, not from a press on the exe; the web
  dial reading is from the browser's usual numbering, checked with a pretend
  controller, not the owner's.
  Checks: `game/tests/test_pad_and_log.gd` (7 tests); 292 tests pass.
* **The camera stands further back, and widens its view when it cannot, 2026-12-20.**
  Owner: *"camera is too close"* (log book pictures in the Antaraya Room) and *"Make
  sure Camera is at sufficient distance all time."* Claude measured the camera's
  distance from the cube at every walkable spot (1 m apart, 4 facings): corridors were
  never under 3 m; fight rooms were under 2.5 m at 11% of spots and under 3 m at 23%;
  quiz rooms and the hall under 2.5 m at about 4%. Fight rooms are small (6.5 by 8 m)
  and roofed, so the camera cannot always stand far back there. Claude's choices: in
  fight and quiz rooms the camera looks from the side with more room sooner (with less
  than 4.5 m behind the cube, not 3.2); with little room it rises to 3.3 m (under the
  roofs at 3.66); the fight-door side view may stand up to 5 m to the side (was 3.4);
  and the walking camera widens its view from 62 to up to 80 degrees when it stands
  closer than 4.5 m, so the cube is smaller in the picture. After: no spot is under
  2.5 m in quiz rooms or the hall; fight rooms 0.2% of walking spots and 5% at the
  fight door (corrected 2026-12-22: the 2.5% first written here was measured with the
  corner views that were then dropped); the nearest anywhere is 2.4 m (was 2.1). Tried and dropped: letting the camera turn
  right round in a fight room, and side views from the corners at the fight door: the
  first made steering to a bridge fail, the second no longer showed the two cubes
  side by side (older tests).
  Checks: `game/tests/test_owner_1218.gd` (the wider view); 293 tests pass.
* **Fight bonuses and moves left in a room, 2026-12-22.** The owner's play notes,
  issues 3 and 4 (IDEATION, 2026-12-22), and the answers "Keep lamp rule, 100 in all,
  words OK".
  - Fight bonus: scoring.json fight_bonus {drained 50, knockout 100}; a knockout is
    the karma's energy at 0 with the child's energy still at starting_energy (6),
    and gives 100 in all. Claude's choices: a win on more energy after round 4 gives
    no bonus (the owner's words name only draining and knockout); the bonus is given
    once per karma, with its 100 (REQ-SCORE-12); it shows as a line on the fight's
    end card and in the "+points" tag with the 100, and as an eighth line on the end
    page ("Fight bonuses"), whose lines now share the same height. Its three
    sentences are new `_claude` words, not yet seen by the owner: approvals list.
  - Moves left: counted from the moves held now (`Rewards.quiz_left`,
    `Rewards.ways_left`), so a lost move counts as left again, as the room offers it
    again (REQ-MOVE-18). Covered Lamps' two ways both give Push, so once Push is held
    it reads "Ways left: 0 of 2". On the quiz board under the "?", at the top right
    of the quiz card, and under "Moves held" in the puzzle room. In How to play the
    line joins the "Moves" words, and the rows sit closer (font 15 to 14) so the page
    still fits its panel; the approved words are unchanged.
  Checks: `test_owner_1222.gd` (9 tests); pictures of How to play, the board, the
  quiz card, the puzzle room, a fight's end card and the end page.
* **Lamps, bridges and the walking camera, 2026-12-22.** The owner's play notes
  (IDEATION, 2026-12-22, issues 1, 2 and 5); Claude's choices (DEC-116), not checked
  by the owner yet. Issues 3 (bonus points) and 4 (moves left in a room) are new
  rules and new words, so they wait for the owner's answers.
  - Lamps (*"not clear which of the lamps are bright"*): the pictures showed a lit
    lamp in a dark karma colour (brown, black) looking duller than an unlit lamp in
    a light one (lilac). Now every unlit lamp is nearly the same dark stone
    (palette lamp_dull_mix #34364a, 0.85) and every lit lamp glows in a warm light
    tinted with its karma's colour (new lamp_lit_mix #fff1c9, 0.55; lamp_glow 1.8,
    halo 0.9, size 1.1). The meaning is unchanged: a lamp lights when its karma is
    defeated (2026-11-18). The owner's words read the other way, so Claude asks.
  - Bridges (*"struggle to activate sometimes because of camera position"*): measured
    from every bridge end with the camera looking 8 ways: a push toward the camera
    never started a quiz room's bridge (0 of 40), because that push was refused (play
    test 2, 9 Dec) and the camera does not come round in the quiz rooms. Now such a
    push starts the crossing after a longer push (new bridge_start_hold_toward 1.1 s,
    against 0.35 s), so a short step back still does not cross by mistake: 192 of 192.
  - Camera (*"Camera angle do not change as smoothly"*): measured over 21 walks in
    the hall and arms: swinging round, the camera went in a straight line and passed
    5 cm from the cube, and the view whipped round (up to 54 radians a second). Now
    it goes round the cube, with a gentle start and stop (new camera_orbit_rate 8; a
    critically damped follow, `WorldView.smooth_damp`). After: at most 15, sharp
    jolts at the 99th in 100 from 195 to 99, never nearer than 0.9 m; time spent
    nearer than 1.5 m unchanged (3.3%).
  Checks: `test_look.gd` (every lit lamp brighter than every unlit one),
  `test_final_play.gd` (every bridge end, camera 8 ways), `test_world_camera.gd`
  (smooth camera; smooth_damp); 298 tests pass.
* **The dungeon's cubes are about 2/3 size, 2026-12-22.** Owner: *"You mentioned the
  space is too constrained for Camera. Do you think you can increase space or reduce
  cube sizes, if it helps?"* Claude advised a smaller cube over bigger rooms: room
  sizes set where bridges, doors and corridors go, and bigger rooms move the whole
  layout of the approved video; DEC-068 lets sizes be tuned after the owner's test.
  Claude showed the Antaraya Room at four spots with the cube at 0.72 (the sample's
  size), 0.6 and 0.5; the owner chose *"about 2/3 size"* (0.5; 0.5 / 0.72 = 0.69).
  Claude's choices: only the dungeon's cubes shrink (walking, on a bridge, the karma
  cubes at the fight doors), new tuning.json cube_world_scale; the fight screen, the
  move cards and the puzzle rooms keep their sizes, because their cameras are fixed
  and framed for those sizes. The cube's wall gap and door ease shrink with it, by
  the same rule as before: cube_wall_reach 0.8 to 0.62, cube_radius 0.42 to 0.29. The
  camera is not changed. Not checked by the owner yet.
  Checks: `game/tests/test_owner_1218.gd` (the dungeon cubes' size); 294 tests pass.
* **The lag the owner felt, 2026-12-23 (DEC-117).** Owner, 2026-12-22: *"Game speed,
  I feel bit lag not serious."* Owner, 2026-12-23, after the tidy-up: *"After this
  find the lag."* (Answering the offer to add frame rate to the log book and fix what
  it shows, with a code change pushed to the repository.)
  - Measured on Claude's machine, with the engine running headless (no graphics), by
    `game/dev/bench_frames.gd`: the walking cube and camera moved only in Godot's 60
    fixed steps a second. At 60 pictures a second they moved on every picture; at 75
    they stood still on 20% of pictures; at 120 on 50%; at 144 on 58%. A cube that
    stops on every other picture reads to the eye as a slight lag even when the
    pictures-a-second number is high. The script work per picture was about 1 to 2 ms
    on that machine, so the game's own code is not what is slow there.
  - Not measured: the owner's screen refresh rate and browser, so it is not known
    that this is the lag the owner felt. **Claude's reading, not confirmed.** It fits
    "bit lag not serious" if the owner's screen runs faster than 60 a second, or the
    browser's timing wobbles. The graphics card's time was not measured (no graphics
    card here).
  - Changed (Claude's proposal, not approved; owner to review on the pull request):
    1. `WorldView` walks once per picture, in slices of at most 1/60 s, so each
       slice is the old fixed step (TECHNICAL_DESIGN.md 8.4 rule 1 changed with it).
       At 60 pictures a second or fewer nothing changes; above 60 the cube and camera
       move on every picture. A slow picture is cut into 1/60 s slices, so the cube
       never takes a long stride through a wall or past a bridge end.
    2. The log book (`?log`, `--log`) records speed: a line every 5 seconds and a line
       for any picture over 100 ms, with the place and the look level, plus the log
       book's own time on its lines and screenshots, because reading a screenshot back
       from the graphics card can itself stall a test play. Its start line records the
       screen's refresh rate (as Godot reports it), vsync and Godot's fixed steps.
       Nothing changes for children: the log book is off without `?log` or `--log`.
  - Left as is: the bridge crossing and the puzzle rooms still move their cube in the
    fixed step (their cameras do not follow the cube, so a stop shows less); the log
    book still takes its screenshots as the owner asked on 2026-12-18.
  - Checks: `game/tests/test_lag_1222.gd` (11 tests); the five walking test files call
    `walk_step` where they called the fixed step; 318 tests pass, tidy check clean;
    the log book run in a real window (software graphics) wrote speed lines and built
    its page. Playtest items 253 to 255.
* **The quality pass on the look, 2026-12-26 (DEC-118).** Owner, 2026-12-26: *"I want
  this to be at the level of quality where someone who does this for a living would be
  impressed."* and *"I won't be around to answer questions so make the creative calls
  yourself."* Every choice below is **Claude's, made on that word; owner to review**.
  The reference is the approved video (DEC-090): its layout, colours, words, lamp rule
  and rules of play are kept. Method: pictures and films of the real game, set beside the
  video; a separate Claude critic listed 15 faults; a second full pass fixed most.
  - Surfaces: stone, wood, plaster, cloth, clouds and tiles are now pictures drawn by our
    own scripts (`tools/art_gen/make_surfaces.py`), with relief. No outside artwork.
  - Light: the lanterns' light is worked out once on this PC (`bake_light.py`) and stored
    in two small pictures, so soft light costs the player's computer almost nothing. If a
    wall, lantern or thing moves, run `game/dev/dump_light.gd` and `bake_light.py` again.
  - One surface program (`art/paint.gd`) draws nearly everything, for the browser's sake
    (W-01), with a film-like curve so bright spots do not burn out.
  - Hall: the approved carpet is woven wool with a tone-on-tone ring of petals; even rows
    of stitches rang when seen from high up, so the wool has no rows. Carved ceiling.
  - Outside: a cloud sea, misty hills, stars and a round moon. Walls sink into the clouds
    with no cut edge (`shore.png`).
  - Signs hang on wooden boards; far room names are hidden beyond 13 m.
  - Lit lamps are equally bright whatever the karma's colour.
  - Camera: it waits about a second before closing in on the cube for a lamp or pillar
    that only passes by (`camera_thing_patience`). Fastest tipping, 99 of 100 pictures:
    4.06 to 0.48 radians a second.
    It goes round the cube at most 3.8 radians a second (99 of 100 pictures, turning in
    corners: 6.4 before) and comes in before a big swing. Still weak: in a small fight
    room it can jump round the karma cube, and it stands in a wall for 34 of 2,016
    pictures of a hard test walk (42 before).
  - The cube slides round lamps, pillars, crates and karma cubes, not through them.
  - Title: all roofs fade in together as the camera comes down.
  - Bridge view: roofs right under the camera are off too, so no bare slab fills a corner.
  - Ending: the shell pieces melt away; the soul is a soft light, not a hard disc; the
    roofs melt; the camera rises before it moves back (it flew through an arch);
    Siddhashila appears as the soul sets out for it, its crescent one smooth horn with
    three round pearls.
  - Speed on this PC, 1600 x 900, no limit, before and after: hall 195 and 169 pictures a
    second, quiz room 236 and 221, bridge end 205 and 195. Other PCs not measured.
  - Download: the game's data file grew from 3.3 MB to about 7 MB.
  - Checks: `game/tests/test_look_craft.gd`; playtest items 256 to 262.
* **A second quality pass, 2026-12-26 (DEC-119).** Owner, 2026-12-26: the same words as
  for DEC-118, sent again. Every choice below is **Claude's; owner to review**. Layout,
  words, rules and lamp rule are kept.
  - The pages (players, mode, moves, goal, settings, quiz, results and the rest) had flat
    boxes over a painted sky. Now the living dungeon rests behind them, veiled, and boxes
    are carved tablets, wells and dark glass (`art/slab.gd`). Why: they looked like a
    different game from the 3D world.
  - Cubes on pages and move cards are pictures of the real 3D cubes (`art/portrait.gd`),
    taken once and kept. Without a screen (tests) the old flat cube is drawn.
  - A fight room has its own camera. It stands by the wall, slides along it, keeps clear
    of both cubes and moves aside when the karma would hide the child's cube. Going in or
    out is a cut under a short, soft dip of the light (0.42 s). Why: in rooms 6.5 by 8 m
    the following camera jumped from side to side and stood in walls. On the hard test
    walk it is never in a wall inside a fight room (in the hall's corners and the
    passages' bends still 25 of 1,956 pictures, under a tenth of a second each), and the
    karma never hides the cube in 1,440 pictures.
    It replaces the fight door's side view of 9 December, whose job it does.
  - Stepping out of a fight room, the view opens along the passage.
  - Turning right round in a passage (3 m wide) is a cut under the same dip of the light.
    Before, the camera swung through the wall and showed the outside for most of a second.
    In the hall it always turns, as the owner asked on 2026-12-22.
  - The yellow prompt no longer flashes empty as its words go.
  - Puzzle pieces are made things (`art/puzzle_props.gd`): blocks with a flower cut in each
    face (`block()` in `make_surfaces.py`), enamel buttons in brass collars, poured beds of
    sand, lacquered gates with brass bars, chevrons let into the floor. Same places, sizes
    and colour names as before; the colours are a little deeper, less neon.
  - The quiz boards read equally well in all four rooms. The yellow prompt sits lower, so
    it no longer covers the cube.
  - The crescent and three dots show on the title page and in the ending only. From the
    North-West quiz room they were seen edge on, as a yellow lump over the clouds.
  - After a fresh critic's list of 15 faults (a helper that saw only the pictures):
    - The clouds are rebuilt: real round heads, soft and moonlit, that heap up against the
      stone. Why: they were flat streaks with near-black gaps and looked like dark water.
    - At the ending Siddhashila stands upright high among the stars (46 m), crescent open
      upward and the three dots under it, and the camera looks up at it. On the map and the
      title page it lies flat to the north as before. Why: the camera looked down at it
      over the clouds, so the rising soul seemed to sink.
    - The shining cube keeps its face and does not burn out to white; the moon and its glow
      are round and lie together.
    - The puzzle rooms' paving was cut by a straight line (its picture ended before the
      rim); their floor has the arm's colour again and the board's "?" reads.
    - The full map's names no longer lie over bridges, dots or each other; the small map
      shows the whole south arm. The hourglass is blown glass. The lamps' stars rock and
      never turn edge on. Dust in the move previews has the karma's own colour.
    - The cube's feet show from behind too and step in turn as it walks, with a small deep
      shadow where it stands. Why: from behind it had no feet and seemed to float.
    - Where a tower goes into the clouds, the clouds now take the stone's faded colour right
      at the wall and keep their folds. Why: the foot ended in a flat sheet with a cut edge.
    - Not followed: the title's view straight from above stays (REQ-START-04), and so do
      the approved words the critic found too many.
  - Checks: twelve new tests in `game/tests/test_look_craft.gd`; playtest items 263 to 271.
* **No sun in the sky, and the music made again, 2026-12-26 (DEC-120).** Owner, 2026-12-26:
  *"Remove sun. It doesn't look good for Siddahila. Can you check the music too"*.
  - **The sky (owner).** The round moon of DEC-118 and its glow are gone everywhere, not
    only at the ending. What it lit stays lit: only the disc is gone. This replaces the
    lines on the moon in DEC-118 and DEC-119.
  - **The rising soul (Claude's choice, owner to review).** Without the moon, the soul
    itself looked like a sun: a big white disc against the open sky. As it leaves the hall
    it now melts into a small point of light with a soft trail behind it.
  - **The music check.** Claude cannot hear; it measured the files. Found: rooms about
    13 dB apart in loudness, plucked notes up to half a semitone out of tune, loops of 4 to
    19 seconds with a dip at each join, flat one-channel sound, hard cuts at each doorway.
  - **Made again (Claude's choices, owner to review by ear).** All 12 tracks, same files,
    places and moods as the approved list: `tools/sound_gen/make_music.py`. Loops of 20 to
    38 seconds, in tune, even in loudness, in stereo with a soft stone-room echo.
  - The music now melts from one track to the next, and the hall's and the arms' tunes go
    on from where they were left.
  - Short sounds that use the plucked string were made again in tune, at about their old
    loudness. The ending's own sounds are soft bells and strings in the music's notes; the
    rising sweeps before sounded like a siren over it on the drawn-out sound picture.
  - Download: the music grew from about 1.1 MB to 3.5 MB.
  - Checks: `test_look_craft.gd`, `test_sound_rules.gd`; playtest items 272 to 275.
* **The owner's two songs in the game, 2026-12-30 (DEC-121).** Asked *"Shall I add the two raps
  to the title page and the winning page, on this laptop only?"*, the owner said: *"Yes, add both"*.
  - Rap number 10 (Indian band, 1:22) plays on the title page, rap number 9 (clean voice, short,
    1:03) on the winning page after Siddhashila. The owner then said: *"I think title page could
    be in loop."* So the title song goes round, back in on the beat after 80 seconds, and the winning song plays once, then the soft
    music returns. As told to the owner before the yes: quiz, puzzle, fights and the Siddhashila scene
    have no singing; the music slider and mute work on both; about 2 MB more.
  - DEC-075 ("No speech in the first version") stays for spoken words. Singing is this new decision.
  - **Claude's choices, owner to review.** The songs are about 3 dB louder than the soft music
    (they were 7). The song goes on through Settings, the player pages and the mode page. How to
    Play, the starting moves and the goals have the soft title music, because children read there;
    back from them the song goes on where it was. From the dungeon or the winning page it starts again.
  - Found by the browser test and fixed: music was unpacked twice on the web, a short stop as the
    title song began and at the first step into each hall.
  - **On the link too, 2026-12-30.** Told that the link would show the new look with the owner's voice and
    that the songs would be public on GitHub, the owner said: *"go live"*. The branch
    `claude/look-craft` (DEC-118 to DEC-121) goes into `main`. The version on the link before it is 11457e7.
  - Checks: `test_sounds.gd`, `test_sound_rules.gd`.
* **Fixing the 40 problems from the full play, 2026-12-09, owner: *"Fix all 40"*.**
  The owner asked Claude to play the whole game and list what was wrong ("You play
  the full game yourself and send me a list of issues you found."). Claude played
  every screen, room, fight and the ending on this PC and the web link and put 40
  problems, each with a picture, on the approvals page. The owner answered "Fix all
  40". Five helpers fixed one part each; the parts were merged and checked together
  (165 tests, tidy check, still 8 surface kinds with one lit kind, W-01). Claude's
  choices for the owner to review (DEC-116). One item was not changed and one needs
  the owner's word:
  - i_mode (the mode page does not say what Kid and Standard mean): not changed. The
    owner said on 2026-11-21: "in game mode selection, no need to tell what changes
    are present in kid mode and standard mode" (REQ-START-14).
  - The faint swastika the sample draws behind the profile, mode and end pages is
    left out (i_ghost): the panels hid most of it, so only grey blocks showed. It is
    still the dungeon's own shape on the title page. Owner to say if it comes back.
  - New words: one line of Claude's, fight_before_few_claude, "The karma takes four
    moves into the fight. You take {n}." (shown only with fewer than four moves; the
    approved line is unchanged), and seven ending captions that are the video's own
    words (keys ending `_video`). "There is no final boss." is the video's line, kept
    as it is; the owner may want it dropped for children.
  - The fight room's lights are softer (key 12 to 6, spot 23 to 10;
    `fight_key_light`, `fight_spot_light` in `data/palette.json` "look"), so the cube
    is coral and the walls rich, as in the video.

  **The walking camera and turning:**
  Claude's fixes for five items of the 9 December list. All numbers are in
  `game/data/tuning.json` with "claude" in their source, for the owner to review (DEC-116).
  - **i_spin, steady turning.** "Up" now means the way the camera is turning to look when a
    press begins, and that way is kept while the press is held. Holding right walks the
    cube to the right in a straight line while the camera swings round behind it; before,
    "right" kept changing as the camera turned, so the cube went round in circles. A short
    tap now turns the cube the whole way. The camera follows only where the cube really
    goes and has 2 m of floor ahead (`camera_follow_room`), so stepping across a 3 m
    passage or pushing into a wall turns the cube but not the view.
    Why: a 5-year-old could not turn corners; the sample's camera-relative rule (dungeon
    sample line 447) only works for a camera that does not chase the cube.
  - **i_cam, the camera too close.** The camera no longer leaves a big room (hall, quiz room,
    combat room) through a doorway, so it stops standing in a narrow doorway with walls on
    both sides. It keeps 0.55 m clear of side walls (`camera_side_clear`). When there is
    less than 2.4 m behind the cube (`camera_room_ok`) it looks from up to 90° to one side
    where there is more room (`camera_swing_cost` 0.6 per radian), so the cube is not seen
    from just above. Looking back into the hall from a passage it stops short of the karma
    lamps (`camera_lamp_clear` 0.9, `camera_lamp_room` 1.6). At a fight door's carpet the
    camera stands to the side, 2.7 m up, and shows both cubes side by side, as in the video
    (`door_view_reach` 1.9, `door_view_back` 3.0, `door_view_height` 2.7).
    Why: the 9 December play found big blurry walls filling the sides and a huge cube;
    the owner's note "Video quality and graphics was dull."
  - **i_gunacam.** Freed Gunas keep 1.8 m from the camera (`guna_camera_clear`); the ring
    size (0.9) moved to `tuning.json` as `guna_ring`, unchanged.
  - **i_fall.** After a fall the cube is put back facing the bridge, ready to try again.
    After stepping back (no shedding move) or crossing, it faces on if there are 3 m of
    floor ahead, else the straight way with the most floor, ties toward the Central Hall
    (`LayoutMap.open_facing`). Landing in a quiz room it stands 2.4 m in, not 1.3, so the
    camera is not on the room's edge.
    Why: it used to face the dark side wall of the passage, 1.7 m away.
  - **i_rebridge.** A crossing starts only after 0.35 s of pushing on at a bridge end
    (`bridge_start_hold`), so turning near a bridge end no longer starts one by mistake.
  - No new material kinds or light kinds (W-01 kept). Checks: `game/tests/test_world_camera.gd`
    (13 tests) and before/after pictures in the scratchpad `fix9/world/`.

  **The look:**
    Claude's choices for the owner to review (DEC-116). Why: the full play found glare, pale
    colours and a cube whose colour changed from room to room, which is most of the
    owner's "Video quality and graphics was dull". All numbers are in
    `data/palette.json` "look"; no new kind of surface or light (W-01: still 8 kinds,
    one lit kind, `dev/count_materials.gd`).
    1. Glare (i_glare): softer lamps that fade more gently, so the spot under a lamp no
       longer turns white: hall lamp 8.5 to 3.0 (falloff 1.4 to 0.9), room lamps 5.5 to
       0.9 (falloff 1.4 to 0.7), the sun 0.35 to 0.12 (it came in through open room
       sides onto the cube's top), a little more fill light (0.18 to 0.34), and the
       colour grade's brightness 1.22 to 1.12 and colour boost 0.85 to 1.0. The glow now
       starts above 1.4, not 1.0, so lit walls no longer bloom into a white haze; the
       glowing things that should glow (stars, soul, far lights) are above it.
    2. The cube's colour (i_cubecol): the cube has a soft light of its own colour
       (0.15), so it keeps its colour from behind; a rougher surface (0.4 to 0.6) so a
       lamp's shine no longer turns its top white; and the walking cube's own light sits
       high under the roof and is soft (1.1 at 2.3 m to 0.5 at 3.3 m), from the "look"
       data instead of numbers in the code. A freed Guna's own light is 0.2, not 0.6,
       so a Guna passing close does not whiten the cube. Stone (Rock) and rust (Anchor)
       poses drop the cube's own light while they last.
    3. A lit lamp (i_lamp): glows in a lighter shade of its colour (so the navy and
       black lamps show), throws more light on the floor (1.4 to 2.4, reach 2.6 to
       3.4 m), and has a soft halo in its colour, drawn like the lantern halos.
    4. Title, top view (i_titletop): the camera is higher (118 to 130 m) and moved, so
       the whole dungeon sits between the title sign and the credit lines; with the
       softer sun the quiz rooms are no longer white blobs.
    5. Title, inside (i_titlefly): after the top view and the tilt, the camera walks
       inside at a child's eye height (2.1 m): from the hall north along the North Arm,
       east at its end and into the Jnanavaraniya Room, then loops (about 22 s of walk,
       33 s in all). Before, it only flew over the roofs. The hall roof is kept away
       while the camera comes down through it.
    6. Faint shapes (i_ghost): the title sign is solid, so the moving dungeon no longer
       shows through it. The sample's faint swastika behind the pages (profiles, mode,
       end page) is left out: the panels hid most of it, so only stray grey blocks
       showed. The swastika is still the dungeon's own shape on the title page.
    7. Signs (i_signs): the "Bridge to ..." and "... Room" door signs are bigger (36 to
       56; inner door 30 to 42), wrap onto two lines, and sit 1.2 m off the wall into
       the corridor, so they are no longer half hidden in the wall. A door sign more
       than 18 m away is hidden: from the hall it sat behind "North Arm" as a small
       unreadable second line. The hall's four lanterns hang near its corners (2.6 to
       4.0 m out), clear of the arm signs.
    Not done here (another file's owner): the fight room's own lights in
    `modes/fight_view.gd` are still 12 (key) and 23 (spot); tried at 6 and 10 they
    give a coral cube and rich walls like the video (picture ba6). Suggested for the
    fight change.

  **The fights:**
  The owner asked Claude to play the whole game and then said "Fix all 40". The fight
  items, and why each was changed:
  1. i_round: the round shown top right stays on the round being played while its
     result shows, and never passes the last round. It had shown "Round 5 of 4".
  2. i_early: no move can be chosen during the opening words (about 3 s). A click or
     1 to 4 then started round 1 early and the next round twice.
  3. i_popup: on a first fight (no earlier four) the pre-fight pop-up highlights the
     first move, not the Fight button that cannot be pressed yet. With the last
     fight's four ready, Fight is highlighted as before.
  4. i_defeat: a won fight ends as the approved sample shows it (crumbleKarma,
     freeNewGuna): a 0.4 s shake, the karma falls away from the top down into soft
     dust of its own colour over 1.8 s (it does not wince; north star), its Guna rises
     out of the dust and grows (1.1 s), floats (0.8 s), then floats to the child's
     cube (1.5 s), which hops twice. The times are in data/fight.json "show", each
     with its sample line. The Guna's sizes (2.6 then 1.8) are Claude's.
  5. i_dots: the energy dots change the moment a move lands, with the words, and the
     video's big floating number shows over the cube: "-N" (pale over the karma, red
     over the child), "0" in white when blocked (sample floatText, damage, blocked).
  6. i_four: a child with fewer than four moves sees "The karma takes four moves into
     the fight. You take {n}." in place of the approved "Each side takes four moves
     into the fight.", which is unchanged and still shown with four moves. The new
     line is Claude's (key fight_before_few_claude); owner to approve.
  7. i_tie: the tie box highlights "Try again" first, so a child pressing A tries
     again rather than leaving. Other two-button boxes are unchanged.
  8. i_mixpad: the highlight always sits on a move A can pick; used moves cannot take
     it. A mouse click on a used move had left A doing nothing.
  9. i_blue: the pre-fight pop-up's preview shows this fight's karma in its own
     colour (black for Mohaniya, and so on), not a plain blue cube.
  10. i_face: each cube turns 0.85 radians from the camera toward the other (the
      sample's side-view turn, line 497; it was 0.5), so they look at each other
      (owner, final_fights: "cube should look each other") and both faces still show.
  Checked by: game/tests/test_fight_view.gd (9 tests), and pictures of a real fight
  and a won fight.

  **The screens, menus and words:**
  The owner asked for all 40 problems from Claude's full play to be fixed. This entry
  covers the screens, menus, words and layout. Why each change was made:

  - **i_enter.** On "Who is playing?", the highlight now starts on the child who played
    last, kept as `last_player` in `meta.json`. Before, Enter made a new player. If that
    child is filtered out or unknown, it starts on the first player. With nobody yet, it
    starts on New player.
  - **i_back.** Esc, B and the controller's Start now close every box made by `Dialogs`.
    They act as its safe button: "Keep playing" on "Stop for now?", the second button on
    any two-button box, and the only button on a message. Why: How to play promises "Go
    back: B", and checklist item 7 says Esc goes back.
  - **i_search.**
    - The search word is cream on the dark bar once the box loses focus. It was dark on
      dark.
    - Esc in the box clears the word. A second Esc, or Down (arrow or D-pad, not the S
      key), goes to the cards.
  - **i_focus.**
    - The title page keeps the highlight on the menu button used last, so How to play and
      Settings come back to themselves.
    - On Welcome back, Right or Down from Continue reaches "Start again", and Left or Up
      goes back.
  - **i_goal.**
    - The words under each goal card wrap inside the card at whole words. The letters keep
      their size; Selawik is wider than the old font.
    - The line break from the video is treated as a space, so no word is left alone.
    - The goal words under the cards are set in balanced lines, so "Siddhashila." no
      longer sits alone.
  - **i_welcome.** "Kid mode run, saved in the …" wraps onto two lines inside the run
    panel.
  - **i_shed.** The move cards start at 128 (was 118). The "Shedding" and "Shielding"
    words are right-aligned before them, so a card no longer covers them.
  - **i_bonus.**
    - The points tag ("+10 bridge bonus", "+25 …") is now a big bold box: 30 px at weight
      800, dark words on the video's warm yellow #ffe278, with a dark edge and a shadow.
    - It sits just above the cube, clear of the room name, pops in, holds for 0.9 s, then
      rises and fades.
  - **i_roomname.** A room's big floating name hides when the camera is nearer than 6.5 m
    (`palette.json` look `room_name_near`). Up close it ran under the small map, and the
    place name already shows top left.
  - **i_map.**
    - The big map covers the game with a near-solid dark screen; the game no longer shows
      through.
    - The key (Karma, Defeated, Quiz + puzzle) is inside the map's panel.
    - The name of the place the cube is in moves clear of the cube's arrow: the hall's name
      goes above the hall, and a quiz room's name goes under its light.
    - A defeated karma's dot is dull grey-lilac with a light ring. It was pale pink, close
      to the red of an active karma.
  - **i_twice.** After a puzzle, a move already held is said once, by the puzzle's own
    banner ("Already held, nothing new"). The world's "You already have this move." box is
    no longer shown for puzzles. The quiz keeps its line.
  - **i_done.** A player whose last run reached Moksha and who has no new run shows all
    eight lamps lit and "Kid mode run complete" (or Standard), in gold. These are the end
    page's own `_video` words. It follows the ending plan: "the child's profile is marked
    complete".
  - **i_mode: not changed.** The owner said on 2026-11-21: "in game mode selection, no need
    to tell what changes are present in kid mode and standard mode". REQ-START-14 says the
    screen does not say what differs. The video's mode page does list differences, but the
    owner's newer words win (DEC-090). This item goes back to the owner.

  **Kevalgyan and the ending:**
  Owner, 2026-12-09: "Fix all 40". Earlier owner note on the goal page: "Show the proper rise to siddhshila".
  - **Kevalgyan (i_keval).** The cube's glow now swells for 1.8 s with the "+200 Kevalgyan" tag over it and nothing
    in the way (the old hall hint is cleared). Only then does the message come. Its card now sits just under the
    yellow banner in the top half, so the glowing cube stays in sight below. The words are unchanged.
    Why: the card used to cover the cube at the very moment it started to glow, and the "+200" tag was hidden
    under the banner.
  - **The soul (i_soul).** The soul is now a warm gold ball made from the shared cube surface (`Shapes.glow_mat`
    with a little shine), lit from the front, and it floats up off the carpet at once. Its glow is 12 faint
    layers. Why: the old soul was pure white at full glow, so it read as a flat disc lost on the white carpet
    centre.
  - **The roofs (i_soul).** The roofs open while the soul rises: each one shrinks to its middle and lifts away
    over 1.1 s, the Central Hall's first. This needs no see-through surface. Why: the roofs used to vanish in
    one frame.
  - **The rise (i_rise).** The camera now follows the soul, a little behind and above it. It goes up out of the
    hall, then north past the three dots to the crescent. At rest it keeps drifting back for 5.5 s to show
    Siddhashila over the dungeon, and it never holds still. The Siddhashila glow is 30 fainter layers (radius 8,
    was 16 layers of radius 23), so it has no visible rings. Why: the camera used to fly 150 m away, so the
    soul became a tiny dot, and then the picture held still for about 6 s.
  - **Words (i_endwords).** The ending shows the approved video's own captions (DEC-090), in the walking view's
    caption bar style, at the same moments as the video: `ending_lamps_video`, `ending_circle_video`,
    `ending_merge_video`, `ending_shine_video`, `ending_release_video`, `ending_rise_video`, `ending_rest_video`.
    They are taken word for word from prototypes/dungeon_walkthrough/index.html lines 1694-1723.
    Claude's note: "There is no final boss." is the video's line and is kept as is. The owner may want it
    dropped for children.
  - Speed (W-01): no new surface kind and no new light kind. The soul uses the shared lit surface, and the glows
    use the existing faint unshaded kind.
  - Numbers are in `data/tuning.json`, each with its source: `keval_glow_wait`, `ending_rise_seconds`,
    `ending_across_seconds`, `ending_rest_seconds`, `ending_follow_back`, `ending_follow_up`,
    `ending_pull_back_seconds`, `ending_roof_open_seconds`.
* **D-pad walks, 2026-12-06, owner: *"Yes, add D-pad"*.** The owner asked whether the
  controller buttons match Path to Moksha (owner, 2026-11-19: controls "Similar to
  path to Moksha"). There the D-pad walks; here only the left stick did, so a
  controller with no sticks could not move the cube. The D-pad (Godot buttons 11 to
  14) now walks too, on the dungeon, bridges and puzzles (`data/controls.json`).
  Menus already took the D-pad. The How to play line now reads "Move: left
  stick or D-pad." (owner, 2026-12-06: "Yes, add it"). Still different
  from Path to Moksha: no screen to change which button does what.
* **Closing the last differences, 2026-12-06, owner: *"Fix the differences
  especially"* the bridge background, the pale Gunas and the font.** Claude's
  choices for the owner to review (DEC-116):
  1. The rope bridge is crossed inside the real dungeon: the world stays on
     screen, the swinging bridge stands where the still one stands (hidden while
     crossing, with the world's own cube), the camera is the walkthrough sample's
     bridge view (lines 1436-1444), and the roofs at both ends lift while crossing,
     as in the video. Rules, timing, words and sounds unchanged. New signs over the
     bridge doors ("Bridge to …", the fight room's name), keys ending `_video`.
  2. On a bridge, left and right now follow where the cube goes on screen. Before,
     on bridges to a fight room, right moved the cube left on screen. Up is still
     forward.
  3. Gunas and lit lamps keep their colour: a softer glow (`guna_glow` 0.55,
     `lamp_glow` 1.0 in `data/palette.json`) instead of one so strong it turned
     them white, and each Guna's halo is a rim drawn behind it (the video shows
     black Samyaktva as a black ball with a pale rim). The ending no longer fades
     the halos.
  4. The lettering is Selawik, Microsoft's free look-alike of the video's Segoe UI
     (owner, 2026-12-06: "Yes, use Selawik"; Segoe UI itself may not be shipped).
     Light, regular, semibold and bold files in `game/assets/fonts`, 44 KB each;
     weights 800 and 900 are the bold one made heavier. Its licence (SIL Open Font
     License 1.1) is added to the Licences file. The minus sign, which Selawik
     lacks, comes from Godot's own font. Words are no longer shrunk by 0.93 or 0.94,
     because Selawik has Segoe UI's widths. A font is not drawn from code; the
     owner allowed it in the same answer.
  5. Mushrooms stand where they stand in the video: the game uses the sample's own
     random numbers (its `rnd()`, from where they stood when it placed mushrooms,
     `mushroom_random_start` in `data/palette.json`, read from the sample in a
     browser). Checked: all 569 game mushrooms sit on the sample's spots. The game
     still leaves out the 43 that would stand in a doorway or on the walking path.
  6. The bridge pictures showed the walking view differed too, so the world now
     follows the walkthrough sample: a blue mist sheet far below with small far
     lights and a deep-blue horizon (lines 1758-1766); corridor floors glow softly
     in the arm's colour; lanterns keep their colour with a soft halo; two warm
     lanterns at each bridge door (lines 1767-1771). Numbers are new keys in
     `data/palette.json` "look"; no old number changed.
  7. The quiz rooms seen from the dungeon now look as in the video (sample lines
     375-397): light floor in the arm's colour, gold rim, five stone pillars, the
     wooden "?" board, four coloured pads, three orange crates and a gold lever
     disc, instead of the white rail, green floor and green board. They are only
     pictures: the quiz board and the puzzle spot are the same Enter spots as
     before, the cube can walk over the crates, and the puzzle view and rules are
     unchanged.
  8. Still different: the video's light beams under the lanterns (a new kind of
     surface would slow the web start, W-01; the floor glow stands in); corridor
     walls seen from the bridge camera are a little darker; the halos are softer;
     the hanging lamp in the middle of a quiz room is left out (it covered the
     room's name).
  9. Speed on this PC after these changes: first web load smooth after about 13.5
     seconds (test build); still one kind of lit surface on the title page; speed
     walk lowest 60, average 60 (the very first walk had one pause to 30 while the
     new surfaces were prepared).
* **Risks still open after the build (2026-12-05):** R-14 (the design's "not
  verified" points: each to be listed as tried or not); W-01 (second-load time, not
  measured in the owner's browser); R-11 (the Mac version untested by anyone on a
  Mac, accepted, DEC-085); the sounds not heard by the owner; look C not compared side
  by side with the approved video by the owner (DEC-040).
* **Risks and open points, as of 2026-12-22 (written 2026-12-23).** Still open from
  the list above: R-14, W-01 (Claude measured a second load of about 4.6 seconds on
  this PC on 2026-12-05; the owner's own timing not given), R-11, the sounds not heard
  by the owner. New: the slight lag the owner felt on 2026-12-22 is not measured,
  because the log book (`?log`) records no frame rate. The draft release
  `v2026.12.22-test` was built from commit 16083d6, so its exe and Mac downloads do
  not have the three commits of the evening of 2026-12-22 (smaller cubes, lamps,
  bridges and camera, fight bonuses).
* **Status files brought up to 2026-12-22, 2026-12-23, owner: *"Tidy-up first"*.**
  Documents only; no game code and no decision changed. `CLAUDE.md` "Where we are",
  `README.md`, `TASKS.md` (Phase 3 and "Open now"), `CANONICAL_JOURNAL.md` (v1.8) and
  the status line of `PLAYTEST_CHECKLIST.md`. Each line checked against the commit
  history, GitHub's build results and these documents. Claude's choices, owner to
  review: everything waiting on the owner is one tick-box list in `TASKS.md` "Open
  now", which replaces the list of 2026-12-05 (all its items carried over); the
  charter's status-only change is a minor version, v1.8; the owner's answers of
  2026-12-05 to 2026-12-22 are not given DEC numbers in the charter, because that
  would mean choosing which of them are decisions. Not checked: the draft release's
  page itself (GitHub's release list could not be confirmed from here); the tag and its
  "success" build were seen.

## RAID register (Risks, Assumptions, Issues, Dependencies)

All raised by Claude on 2026-11-26 unless marked. Owner: the owner (Solo mode).
Status OPEN unless marked.

### Assumptions (Y = the project rests on it)

| ID | Assumption | Rests on it | How it gets tested |
|---|---|---|---|
| A-01 | Children aged 5 to 10 can understand and play blind, turn-based fights with 4 moves | Y | Children play a build (playtest) |
| A-02 | A 3 to 5 minute sitting (owner, 2026-11-16) is enough to make progress, with saving | Y | Time children in a playtest |
| A-03 | The Godot 4 web version runs well enough on the Paathshala PC and home PCs in look C | Y | An early web build on the real Paathshala PC. Which PC and browser: not established |
| A-04 | Browser saving can do what DEC-011 needs (20 to 30 profiles, run in progress, Hall of Fame) | Y | Answer Q13, then test in the browser |
| A-05 | Look C can be made from code in Godot (DEC-008) | Y | A Godot look sample set beside the reference video |
| A-06 | The Jain content is correct. "Teacher check passed" (2026-11-19) is read by Claude, not confirmed, as covering quiz wording, headgear and pairings; it came before the karma colours were approved (2026-11-22) | Y | Teacher check (Q15). 2026-11-27: owner, *"No check needed"* (DEC-038). Not tested before release; status ACCEPTED untested |
| A-07 | The community accepts the player's cube acting against karma cubes (owner's own question, 2026-11-23) | Y | Teacher or elder check (Q20). 2026-11-27: owner, *"No need"* (DEC-039). Not tested before release; status ACCEPTED untested |
| A-08 | The game's numbers (scores, swing, fight balance) suit children. They were chosen by Claude, accepted by the owner, and checked only by simulation | N (can be tuned) | Playtest |
| A-09 | The stall volunteer can start and run the game without the owner | Y | Hand-over test before release |

### Risks

| ID | Risk | Impact | Likelihood | Plan |
|---|---|---|---|---|
| R-01 | The whole design was approved before any child played it, so the build rests on A-01, A-02 and A-08 | High | not established | Playtest early; keep numbers in data so they can change |
| R-02 | **Strongest case against building it:** for a 5 year old, 14 moves, blind fights, 12 swinging bridges and the Kevalgyan order rule may be too much to follow in 3 to 5 minute sittings | High | not established | Owner's answer needed (Q10) |
| R-03 | **Most likely way it fails:** the web version, which is a must (DEC-006), meets its limits late (speed on school PCs, saving per device) after the look has been built for the exe | High | not established | Build and test a web version first in Phase 3. Owner's answer needed (Q10) |
| R-04 | The approved reference video exists only on this PC; it is too large for plain git | Medium | not established | Q18. 2026-11-27: replaced by R-10 (same risk, ACCEPTED by the owner, DEC-041) |
| R-05 | Screenshots of other companies' games in `docs/reference_screenshots/` would be published if the repository is public | Medium | not established | Q19 before the first push |

### Updates to risks (2026-11-26)

- **R-02:** owner: *"Accept the risk, check at the playtest"* (DEC-025). Status
  ACCEPTED. Checked at the Phase 4 playtest.
- **R-03:** owner: *"Build and test the web version first"* (DEC-025). Status OPEN,
  with this plan: the web version is built and tested first in Phase 3.
- **R-05:** closed by DEC-020: the screenshots stay out of GitHub (`.gitignore`).
  Status CLOSED, 2026-11-26.
- **R-06 (new, Claude):** the problem statement and outside read-back were skipped
  (F6, F7). Risk: nobody outside the project has checked why children need this game,
  only that the design is liked. Status ACCEPTED by the owner's skip (bypass log).
- **R-07 (new, Claude):** with no learning check in the first version (DEC-024), the
  release cannot show whether children learn the eight karmas. Status ACCEPTED
  (owner's decision).

### Updates to risks (2026-11-27)

- **R-08 (new, Claude):** the stop reasons are checked "at the playtest with children"
  (DEC-028), but no date is set for that playtest. If the playtest slips, the check
  slips with it and the build keeps going on untested beliefs (A-01, A-02, A-08).
  Status OPEN. Plan: Phase 2 item R4 writes what counts as pass or fail before the
  playtest; the playtest date is the owner's to set.
- **I-02** (stop reasons with no date): settled by DEC-028 as a check point. Status
  CLOSED, 2026-11-27, with R-08 left open.

### Issues

| ID | Issue | Status |
|---|---|---|
| I-01 | Some older text still says "not approved" for points the owner approved on 2026-11-26: `COMBAT_DRAFT.md` §7.7 and §12 (fight camera, look), `PUZZLE_QUIZ_DRAFT.md` §7.5 and §7.6, and the "not yet decided" list in `DECISIONS_SUMMARY.md` (look, fight camera, cube colours). `DECISIONS_SUMMARY.md` §18 says it is the later word, so nothing is wrong to build from. Left unedited | OPEN |
| I-02 | The stop reasons approved on 2026-11-22 have no date (Q5) | OPEN → CLOSED 2026-11-27 (DEC-028; see "Updates to risks (2026-11-27)") |

### Dependencies

| ID | Dependency | Status |
|---|---|---|
| D-01 | Godot 4 (free download) installed on the owner's PC; version not chosen (Q11) | OPEN. 2026-11-27: version rule set (DEC-036: newest stable Godot 4 on the day the build starts); not installed yet |
| D-02 | A GitHub account and repository (Q7). The owner's Path to Moksha repository is on GitHub | OPEN → CLOSED 2026-11-27 (repository created, first push checked; DEC-027). GitHub Pages for the web version (DEC-030) is not set up yet |
| D-03 | Teachers for the content checks (Q15, Q20) | OPEN → CLOSED 2026-11-27: not needed (DEC-038, DEC-039) |
| D-04 | Whoever records the music and voices (Q14) | OPEN → CLOSED for now 2026-11-27: computer-made sound (DEC-037). Who makes it and with what: not stated (Design Gate D4) |

R-09 (raised by Claude, 2026-11-27, OPEN): the owner prefers progress that follows the
child and one shared online Hall of Fame. Both need an online store outside GitHub
Pages, an account for it that only the owner can create, and children's data kept
online and visible to anyone with the link. Plan: the owner chooses the method and
what the shared Hall of Fame shows (checklist td2_*), then Design Gate D3 is written.

R-10 (2026-11-27, ACCEPTED by the owner, DEC-041): the approved reference video
exists in one copy, on the owner's PC. If that PC fails, the video is lost; the frames
and scripts to rebuild it are also not in git.

### Risk status, as of the review of 2026-11-27 (Claude)

The rows and notes above are kept as written; this is where each stands now.

- **R-01** OPEN. Stays open until children play (R-08).
- **R-02** ACCEPTED (DEC-025).
- **R-03** OPEN, plan "Build and test the web version first" (DEC-025).
- **R-04** replaced by R-10.
- **R-05** CLOSED (DEC-020).
- **R-06, R-07** ACCEPTED.
- **R-08** OPEN. DEC-032 says the playtest comes after the owner's own successful test,
  with no number, place or date. The check of the stop reasons (DEC-028) therefore has
  no date either.
- **R-09** CLOSED 2026-11-27 with conflict C-01 (DEC-043: nothing kept online). The
  paragraph above still says OPEN; it was written before C-01 closed. One related
  question stays open: Q36.
- **R-10** ACCEPTED (DEC-041).
- **I-01** OPEN. **I-02** CLOSED.
- **A-06, A-07** ACCEPTED untested (DEC-038, DEC-039).

### Updates to risks (2026-11-28)

- **R-11 (new, Claude):** the Mac download (DEC-073) cannot be tried from this Windows
  PC, and nobody is named to try it on a real Mac. "The Mac version runs" is in the
  Definition of Done (DEC-069). Status OPEN. Plan: the owner names someone with a Mac
  before release (`TASKS.md` Q38).
- **A-03 update:** the Paathshala plays by the web link (DEC-072), on a digital board
  with a laptop connected (DEC-073 note). Which laptop, Windows version and browser:
  not established. The speed check of DEC-077 (e) needs that laptop.
- **R-08** still OPEN: the playtest has no date (DEC-032); DEC-077 adds no date.

### Updates to risks (2026-11-28, follow-up answers)

- **R-11** OPEN → ACCEPTED by the owner (DEC-085): the Mac download ships without
  anyone opening it on a Mac. Mac families have the web link as well (DEC-073). The
  question of how Definition of Done 2b is then met is conflict C-04.
- **R-12 (new, Claude):** DEC-077 (e) asks for speed measured on at least one other PC
  before release. The Paathshala laptop cannot be used (DEC-083) and no other PC is
  named. So the "never under 30" target is measured on this PC only, and "slow or
  lagging" on other PCs is unchecked. Status OPEN. Plan: the owner names a second PC,
  or accepts the risk in writing.
- **R-13 (ACCEPTED by the owner, DEC-084):** at the Paathshala every character lives
  inside one browser on one machine. The board one day and the laptop the next gives
  two sets of characters; clearing the browser data loses them all.

### Updates to risks (2026-11-28, round 5)

- **R-11** ACCEPTED, and Definition of Done 2b now says how it is met (DEC-093).
- **R-12** OPEN → ACCEPTED by the owner: *"This PC only, risk accepted"* (DEC-094).
- **R-14 (new, Claude; ACCEPTED by the owner's approval, DEC-097):** the technical
  design has 23 points marked "not verified" that can only be tried once building
  starts. Any of them may turn out wrong and change the design. Plan: each is tried in
  the first build step that needs it; a change goes in this log as a dated note.
- **R-15 (new, Claude; ACCEPTED, DEC-100):** the playtest pass or fail for lines 1 and
  2 has no number: *"No number, I judge by watching"*, and after a fail *"I decide on
  the day"*. A judgement made after seeing the results can drift toward a pass. The
  five lines themselves are written before the playtest (DEC-100), which is what
  `TASKS.md` R4 asked for.

### Updates to risks (2026-11-28, last points)

- **R-16 (new, Claude; Low):** a removed child with no Hall of Fame place: whether a
  new child may take that name was not asked (DEC-106 covers only names with a kept
  place). Claude's proposal, not approved: the name is free again. Status OPEN. Plan:
  put to the owner at the build step that makes the profile screens (step 10), before
  that step is called done.
- **R-16** OPEN → CLOSED 2026-12-05 by DEC-114.

## Conflicts

**C-01 (CLOSED 2026-11-27).** The owner, with both sides in front of them: *"No online
account."* **DEC-043 replaces DEC-034 and DEC-035:** characters, progress and the Hall
of Fame are kept on each computer; nothing is kept online; there is no login and no
code (that part of DEC-034 stands). A child's character on the Paathshala PC is not
there at home. R-09 is closed with it. Work on saving (Design Gate D3) can go on.
What was open:
- Side A, DEC-034 and DEC-035, owner 2026-11-27: *"Yes, one shared list"* and *"I
  prefer 1 shared online"*. One character list and one Hall of Fame, the same on every
  computer.
- Side B, owner 2026-11-27, later (checklist t3_store): *"No Online account."*
- Why they clash: GitHub Pages only serves files. A list that is the same on every
  computer has to be stored somewhere online, and every such store needs an account.
  GitHub cannot be that store safely: the game would have to carry the owner's secret
  key in public.
- By the rule of DEC-023 the newest dated statement wins, which would mean characters
  and Hall of Fame stay on each computer. Not applied until the owner has seen both
  sides together.

**C-04 (OPEN, opened 2026-11-28).** Numbered C-04 so it is not confused with clashes
C-1 to C-3 in `REQUIREMENTS.md`.
- Side A, DEC-069, owner 2026-11-27: *"Yes, add "the Mac version runs"."* (release
  Definition of Done, item 2b).
- Side B, DEC-085, owner 2026-11-28: *"Ship it untested, as a written risk"*.
- Why they clash: if nobody opens the Mac download on a Mac, nothing shows that "the
  Mac version runs", so item 2b cannot be ticked on evidence.
- Impact: the Release Gate (Phase 5) cannot close item 2b as written. Nothing before
  Phase 5 is blocked except R6 of the Requirements Gate.
- Options for the owner:
  1. A wording offered by the coordinator, not approved: 2b is met when the Mac
     download is built without errors and the web link is the stated fallback, with
     the risk written.
  2. Keep 2b as worded and name someone to open the download on a Mac before release.
  3. Take 2b out of the Definition of Done.
- Recommendation: none; this is the owner's call. Status OPEN until the owner rules.
- **Ruling, 2026-11-28 (owner, checklist r5_macdone, "Use your suggestion"; DEC-093):**
  option 1. Item 2b counts as done when the Mac download builds without errors and
  the web link works as the fallback, with the risk written down. **C-04 CLOSED
  2026-11-28.** Residual risk: R-11 (accepted).

## Skipped checklist items (bypass log)

| Item | Phase | Date | Instructed by | Accepted risk |
|---|---|---|---|---|
| F6 Problem statement | 1 Formal setup | 2026-11-26 | Owner, checklist fs_problem: *"Skip it"* | R-06 |
| F7 Outside read-back | 1 Formal setup | 2026-11-26 | Owner, same answer | R-06 |

Not a bypass, recorded here so it is not lost: the stop reason "could not finish the
first fight" was dropped by the owner (*"Ignore it. I do not remember context
anymore"*, 2026-11-26). F12 itself is **not** skipped; it stays open for a date or
check point (`TASKS.md` Q5b).

2026-11-27: F12 was closed by the owner's answer (DEC-028), not by a skip. No new
skips.

| Item | Phase | Date | Instructed by | Accepted risk |
|---|---|---|---|---|
| R1, the "how it is checked" part only (147 build-list points with "Check: none yet") | 2 Requirements | 2026-11-28 | Owner, checklist n2_checks: *"Write checks step by step"* (DEC-091) | Points enter the build with no written check; a point can be built without anyone agreeing how it is proven. Each build step stays not done until its checks are written (DEC-091) |

## Changes to the working rules

- **2026-12-26, one exception to "Git is the only backup".** The owner asked for the old
  and the new version to be saved in the Karma Dungeon folder. They are in
  `saved_versions/` (two Windows games and a comparison video), kept out of git like all
  build output. The code of both stays in git: 11457e7 (old), cea85af (new).
