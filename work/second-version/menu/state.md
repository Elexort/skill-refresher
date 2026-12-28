# State of the work on 0.6.0

Doing: committed as 013a007 and pushed; reviewed by agent a41deadcd8f85669c. All its findings are fixed (not the debt: SKILL.md ranked in three places,
`name_it`/`name_new` and `add_all`/`many_on` overlap: for the report), and three later wishes of the developer are in: a group with none on goes straight to the days,
clones belong to "all" but for the user's own (`own_work`), a real `--help`. WSL 555 ok, Windows being run. Then: commit, push, CI, real consoles by hand,
the same reviewer again (its answer into a file), the dialogues read as a newcomer, screens.md, report.md, clean up `$TMP/sr` and old `$TMP/sr-*`.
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

## Left
tests (screens, console on Windows, install, Ctrl+C); demo.py; docs, README, readme-draft-ru, SKILL.md, CHANGELOG, ARCHITECTURE; suite on three systems; review; screens.md; report.md; delete esc.*, console.py
- The twin: names chosen: how=Get-How, busy=Show-Busy, calm=Hide-Busy, paint=Get-Green, question/row/under/reply=New-Question/Add-Row/Set-Under/Read-Reply, targets/survey=Set-Targets/Test-Targets, judge=Test-Copies, set_source=Select-Source, agree=Confirm-Copies, many_on=Enable-Many, one/one_on=Set-One/Edit-One.
- A Ctrl+C in the few ms while the shell starts `dd` is heard only after the next key: known, accepted (tests wait 0.2 s).
