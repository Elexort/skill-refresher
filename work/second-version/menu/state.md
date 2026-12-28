# State of the work on 0.6.0

**The second round** (top of `brief.md`, sections A to E) is in progress; the first (7b3ef31) was reviewed three times and accepted. ARCHITECTURE.md, CLAUDE.md and docs/choice.md are being
edited by the lead: not touched, lines for them go into `report.md`, which is written anew for 0.6.0 as a whole. Not more than 8 scenarios at once here, WSL and the reviewer's included.
Order: C (choice), A, B, D in both scripts; tests; E; suites; reviewer (Opus, high; C first, A5); push `dialogue`, CI; screens.md anew; report.
Done so far: C (9734c82), A, B, D, E's documents (a066de6); reviewed (review-2.md: 8 faults, being fixed, then the same reviewer looks at the change of C once more). Left: suites, push `dialogue`, CI, screens.md, report.md. Scratch: `$TMP/sr2` (ed.py: exact replacements).
Decided: a line is broken only where both outputs are a terminal; spaces inside a command or a path are marked (`NB`), so that they stay together; "Nothing was changed." stands in the same paragraph.
For the report: GitLab does not tell an unknown asker whether a repository is a fork; a silent one younger than 30 days but older than the version still stops the choice, as the brief says, though it could not be chosen.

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
