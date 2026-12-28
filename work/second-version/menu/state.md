# State of the work on 0.6.0

Doing: 013a007 and ec48027 pushed; reviewed twice by agent a41deadcd8f85669c, all its findings fixed (not the debt, which goes into the report: SKILL.md ranked in three
places, `name_it`/`name_new` and `add_all`/`many_on` overlap). The second round's fixes (a renamed repository in `install`, git broken off, a folder that may not be
written to, words) are in the commit after ec48027: WSL 562 ok, Windows 587 ok and `breaking_off_git` by itself. Left: the third round of the review (only that commit), CI on the four machines
(macos-latest got no machine for ec48027), report.md, clean up `$TMP/sr`. Real consoles tried by hand: cmd, PowerShell 5.1 and pwsh with the starter, Ctrl+C at a question and while it searches.
Decided after the review: `install` of a skill that is on from another source is refused (with the command `remove`); of one that is on from here the new folder gets
the installed version, the waiting one goes on waiting; after a held Ctrl+C both say how it went and leave.
- On Windows a snippet is run by `TRY=$TMP/sr/a.py python -X utf8 -u $TMP/sr/try.py`.
- Not more than 8 scenarios at once on this machine, WSL included.
- Scratch: `$TMP/sr/` (`wtry.sh SNIPPET.py` runs a snippet with the suite's names in WSL; a.py, b.py are such). Delete at the end.

## Decided by me (to be told in the report)
- `install` asks only when no program is named: with programs named it never asks, also in a terminal; another skill of the name is then left alone and said.
- What a person agreed to replace is asked before anything is turned on (`$T/agreed`), `turn_on` itself never asks.
- `.program/folders`: "own <folder of the list> <new place>", so that a moved folder has a name.
- The files are downloaded before the skill is written down; from then on Ctrl+C is held until all is in place.
- A command shown to be copied is the one from the web while nothing is turned on yet (the program goes away then): 0.5.0 showed a path that was deleted.
- Labels are "GitHub: owner/repo" everywhere.
- A hidden console with the screen read back (tests/terminal.py) for the suite on Windows.
