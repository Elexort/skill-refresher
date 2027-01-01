# State of the wave of critics

Written by whoever is in charge of the wave. Brief: `brief.md`. What every critic is told: `tasks/common.md` (and `tasks/github.md`); each view's task: `tasks/<view>.md`. Tools for copies and whole runs: `local/critics/tools/` (`take.py`, `suite.py`, `suite-wsl.sh`), logs: `local/critics/logs/`. Temporary files: `critics/<view>/` in the scratch folder of the session.

Looked at: branch `critics`, `d68ab15`.

## Whole suites before the beginning

- Windows, `--together 4`: passed, 0 failures (`local/critics/logs/suite-windows.log`).
- WSL with the shell and awk of macOS, `--together 6`: four scenarios of the dialogue were cut off by the 170 s limit of `terminal.py` while five critics were at work (`suite-wsl.out`): `dialogue`, `dialogue_addresses`, `dialogue_several`, `in_one_place`; repeated alone: `logs/again-*.out`.

## Critics

Waves of five; a result counts when its file stands in order and its last message has come.

| wave | view | model | state | result |
|---|---|---|---|---|
| 1 | architecture (A) | Opus xhigh | done | 3 of weight 2 |
| 1 | security (S) | Opus xhigh | done | 3 of weight 1, 2 of 2; `local/critics/security.md` |
| 1 | documents (D) | Sonnet high | done | 3 of weight 2 |
| 1 | completeness (M) | Opus high | done | 7 of weight 2 |
| 1 | texts (T) | Opus high | done | 1 of weight 1, 5 of 2 |
| 2 | claims (C) | Sonnet high | started 15:20 | |
| 2 | odd (O) | Opus high | started 15:20 | |
| 2 | twins (W) | Sonnet high | started 15:20 | |
| 2 | environments (E) | Sonnet high | started 15:20 | GitHub: 4 machines until 16:30 |
| 2 | long-life (L) | Opus high | started 15:20 | |
| 3 | first-time (F) | Sonnet high | | |
| 3 | agents (G) | Opus high | | |
| 3 | real-skills (R) | Sonnet high | | GitHub: 5 machines |
| 3 | neighbours (N) | Opus high | | |
| 3 | tests (H) | Opus high | | task `tests-view.md`; GitHub: 7 machines, 2 of them macOS |

If a limit has stopped them: the same ones go on by a message (ids below), else a new one with the same prompt and "your file is begun, go on from it".

Ids (for a message): architecture a7c40a1e6edc2f92c, security ad66335f66e4f9069, documents a395db52fbae07902, completeness a28ff349622e300a3, texts af93d54d5fe6e2bcc

## Messages of the lead, taken in

- `--all` is to mean all skills, `--for-all` all programs, `rollback` goes back: in `tasks/agents.md`, `claims.md`, `common.md`.
- Our own skill has had a critic of its own: left out of the views C, T, G. What wave 1 had on it: `own-skill/from-the-wave.md`. His six remarks on README and the answers (`own-skill/report.md`, "For the others") go into `report.md` together with T and C. **To do.**

## Checking

My repetitions: `local/critics/checks/wave1.py` by `local/critics/tools/check.py` (Windows) and `check.sh` (WSL), output in `local/critics/logs/check1-*.log`.

After each wave: every finding of weight 1 and 2 repeated, of the rest a sample; notes in `checks.md`.

## Left to do

Waves 1 to 3, the checks, `report.md`, commits on `next` with `[skip ci]` (no push), branches `try-critics-*` and temporary folders gone. When the lead says that `proxy` and `after-antiviruses` are finished: merge them into `critics`, look at what has changed.
