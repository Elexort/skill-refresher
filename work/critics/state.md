# State of the wave of critics

Written by whoever is in charge of the wave. Brief: `brief.md`. What every critic is told: `tasks/common.md` (and `tasks/github.md`); each view's task: `tasks/<view>.md`. Tools for copies and whole runs: `local/critics/tools/` (`take.py`, `suite.py`, `suite-wsl.sh`), logs: `local/critics/logs/`. Temporary files: `critics/<view>/` in the scratch folder of the session.

Looked at: branch `critics`, `d68ab15`.

## Whole suites before the beginning

- Windows, `--together 4`: started 13:46 → `local/critics/logs/suite-windows.log` (ends with EXIT)
- WSL with the shell and awk of macOS, `--together 6`: started 13:44 → `suite-wsl.log`, what is not ok in `suite-wsl.out`

## Critics

Waves of five; a result counts when its file stands in order and its last message has come.

| wave | view | model | state | result |
|---|---|---|---|---|
| 1 | architecture (A) | Opus xhigh | started 13:50 | |
| 1 | security (S) | Opus xhigh | started 13:50 | also `local/critics/security.md` |
| 1 | documents (D) | Sonnet high | started 13:50 | |
| 1 | completeness (M) | Opus high | started 13:50 | |
| 1 | texts (T) | Opus high | started 13:50 | |
| 2 | claims (C) | Sonnet high | | |
| 2 | odd (O) | Opus high | | |
| 2 | twins (W) | Sonnet high | | |
| 2 | environments (E) | Sonnet high | | GitHub: 4 machines until 16:30 |
| 2 | long-life (L) | Opus high | | |
| 3 | first-time (F) | Sonnet high | | |
| 3 | agents (G) | Opus high | | |
| 3 | real-skills (R) | Sonnet high | | GitHub: 5 machines |
| 3 | neighbours (N) | Opus high | | |
| 3 | tests (H) | Opus high | | task `tests-view.md`; GitHub: 7 machines, 2 of them macOS |

If a limit has stopped them: the same ones go on by a message (ids below), else a new one with the same prompt and "your file is begun, go on from it".

Ids: (none yet)

## Checking

After each wave: every finding of weight 1 and 2 repeated, of the rest a sample; notes in `checks.md`.

## Left to do

Waves 1 to 3, the checks, `report.md`, commits on `next` with `[skip ci]` (no push), branches `try-critics-*` and temporary folders gone. When the lead says that `proxy` and `after-antiviruses` are finished: merge them into `critics`, look at what has changed.
