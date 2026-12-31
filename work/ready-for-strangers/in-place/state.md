# State of "the dialogue keeps to one place"

**Design (decided)**
- `say` (`Write-Out`) is a result wherever it is written: with somebody asked it first takes the answered question off the screen. `tell` goes.
- `notice` (`Add-Notice`) waits for the next question and is shown above it, as a part of it; if a result comes first it is dropped.
- `ask`, `remark`, `read_line` count the lines they take into `$DRAWN` ("WIDTH LINES"), `wipe` goes up by them. Another width in any record, 0 (unknown or up to 20), `TERM`
  dumb or (sh) empty: nothing is erased. Counting goes low: only ASCII takes room.
- `?`: the help becomes the text above the question (`above`), so there is one question at a time. A wrong address: the reason as a notice, the question once more; `reply again` goes.
- `apart`: the first result of a request gets the blank line before it.
- "Nowhere else": not from a menu (`from_menu`); for `install` of an enabled skill it stays, for it repairs and takes up copies.
- Tests: Linux has the raw stream: log as before, and a small terminal for the screens, rules held against every dialogue. Windows: `talk` runs with TERM=dumb, scenarios of their own for replacing.

**Done**: both scripts, tests, documents, first review (Opus), its findings fixed in 6b85e45: Ctrl+Z (trap CONT), "Nowhere else" goes only from the menu (`from_menu`).
**To do**: second look of the same reviewer; whole suites (logs all-win.log, all-wsl.log, all-mac.log here: delete after); screens.md by `tests/demo.py --answers`; delete look.py, trial.patch, notes.md, wsl.sh.

**For the report**: what others write while a question waits (a job in the background) cannot be known. `install`, Exit at the question: nothing is left on the screen, as nothing was said there before. A review by hand must name both scenarios: the word `in_one_place` runs that one alone.
