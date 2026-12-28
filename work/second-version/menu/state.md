# State of the work on 0.6.0

**The second round** is done and pushed (37afb45, with the lead's five last changes): four looks of a reviewer, `review-2.md` to `review-5.md`. What it is, how it was checked and what is open
for the lead: `report.md`.

Decided after the review: `install` of a skill that is on from another source is refused (with the command `remove`); of one that is on from here the new folder gets
the installed version, the waiting one goes on waiting; after a held Ctrl+C both say how it went and leave.

## Decided by me (to be told in the report)
- `install` asks only when no program is named: with programs named it never asks, also in a terminal; another skill of the name is then left alone and said.
- What a person agreed to replace is asked before anything is turned on (`$T/agreed`), `turn_on` itself never asks.
- `.program/folders`: "own <folder of the list> <new place>", so that a moved folder has a name.
- The files are downloaded before the skill is written down; from then on Ctrl+C is held until all is in place.
- A command shown to be copied is the one from the web while nothing is turned on yet (the program goes away then): 0.5.0 showed a path that was deleted.
- Labels are "GitHub: owner/repo" everywhere.
- A hidden console with the screen read back (tests/terminal.py) for the suite on Windows.
