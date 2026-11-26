# Karma Dungeon — drafts for approval, round 4

**Status added 2026-11-23 (body below is unchanged and is history).** From `IDEATION.md`:
the owner accepted the recommendation of this draft on 2026-11-23 ("I accept the idea to
go with Godot 4"). On 2026-11-25 the owner added: "Go with Godot 4 and use godot to create both web
version and exe version", and playing from a web link with nothing to install "is a
must". So the web version this draft
calls "the one real rival" is now made as well, from the same Godot project. The current wording lives in `COMBAT_DRAFT.md`,
`PUZZLE_QUIZ_DRAFT.md`, `SOUND_DRAFT.md` and `DECISIONS_SUMMARY.md`, which say "Shedding
moves" and "Shielding moves" for the two move groups.

**Status (2026-11-22): Claude's draft. Not approved.** Written in reply to the owner's
Round 3 note on the game engine: "What other options I have for free game development. Do
we have option which is even better for Game development in my system context and is
free"

## 1. Your PC

Checked on this PC (2026-11-22): Intel Core i7-8750H processor, 16 GB memory, NVIDIA
GeForce GTX 1060 graphics card, Windows 10. This PC can run every tool listed below, so
the PC does not limit the choice. What should decide it is the children's PCs (often
weaker, with no separate graphics card) and who will look after the game later.

## 2. The free options

| Option | Cost | Fit for Karma Dungeon | Weight on your PC | Main drawback |
|---|---|---|---|---|
| **Godot 4** | Free for ever, no account, no conditions | Good: 3D, lights, animation, controllers, sound, saving, one-step Windows program. Can also make a web version | Small (under 100 MB) | A new editor to learn (a week or two) |
| **Web version (Three.js, what the samples use), packed as a Windows program** | Free | Good: every approved sample carries over as it is; can also be played from a web link with nothing to install | Small | No editor: everything is code. Saving, controllers, sound and packing are put together from separate parts |
| **Unity (Personal plan)** | Free below a yearly income limit; needs an account | More power than this game needs; the most tutorials | Heavy (many GB) | Its language is C#, not like Python. The owner company changed its terms in 2023 and withdrew the change after protest |
| **Unreal Engine 5** | Free below an income limit; needs an account | Built for realistic big-budget 3D; far more than this game needs | Very heavy (tens of GB) | Hard to learn; games made with it are large and slow on weak school PCs |
| **Panda3D or Ursina (3D in Python)** | Free | Possible: it is real 3D and stays in Python | Small | Small community, fewer ready-made tools, and making the Windows program is rougher |
| **Python with Pygame (as Path to Moksha)** | Free | Poor: built for flat 2D | Small | The 3D dungeon would have to be written from nothing |
| **GDevelop, Defold** | Free | Poor: mainly for 2D games | Small | Not meant for a 3D dungeon |

## 3. Is anything better than Godot here?

- **More powerful: yes** (Unity and Unreal). **Better for this game: no.** Their extra
  power is for large, realistic games. Karma Dungeon is a small, cute 3D game. They would
  add weight, accounts and licence terms, and Unreal would run worse on children's PCs.
- **The one real rival is the web version.** Its strong points: nothing approved so far
  has to be rebuilt, and a child could play from a link without installing anything. Its
  weak points: there is no editor, so every change goes through code, and the team would
  depend more on Claude to make changes.
- **Godot covers most of the web version's advantage** because it can also make a web
  version of the same game, alongside the Windows program.

**Recommendation: Godot 4**, unchanged. The cost of choosing it is that the approved
samples (made in Three.js) are rebuilt in Godot to the same look; they were always meant
as throwaway samples.

**The one thing that would change the recommendation:** if playing from a web link, with
nothing to install, matters more than a Windows program like Path to Moksha, the web
version becomes the better choice.
