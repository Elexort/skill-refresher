# State of the wave of critics

Written by whoever is in charge of the wave. Brief: `brief.md`. What every critic is told: `tasks/common.md` (and `tasks/github.md`); each view's task: `tasks/<view>.md`. Tools for copies and whole runs: `local/critics/tools/` (`take.py`, `suite.py`, `suite-wsl.sh`), logs: `local/critics/logs/`. Temporary files: `critics/<view>/` in the scratch folder of the session.

Looked at: branch `critics`, `44e652a` (same script as `next` before `for-all`). `for-all` is merged into `next` (`94663b1`); findings it overtakes are named in `report.md`. No reset of the worktree mid-wave (lead's word); do it between waves when more is needed.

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
| 2 | claims (C) | Sonnet high | done | 12 of weight 2 |
| 2 | odd (O) | Opus high | done | 1 of weight 1, 4 of 2 |
| 2 | twins (W) | Sonnet high | done | 3 of weight 2 |
| 2 | environments (E) | Sonnet high | done | 3 of weight 2 |
| 2 | long-life (L) | Opus high | done | none above weight 3 |
| 3 | first-time (F) | Sonnet high | done | 1 of weight 1, 3 of 2; |
| 3 | agents (G) | Opus high | done | 9 of weight 3; |
| 3 | real-skills (R) | Sonnet high | done | 2 of weight 1, 6 of 2; GitHub: 5 machines |
| 3 | neighbours (N) | Opus high | done | 2 of weight 1, 5 of 2; |
| 3 | tests (H) | Opus high | done | 1 of weight 1, 7 of 2; task `tests-view.md`; GitHub: 7 machines, 2 of them macOS |

If a limit has stopped them: the same ones go on by a message (ids below), else a new one with the same prompt and "your file is begun, go on from it".

Ids wave 1: architecture a7c40a1e6edc2f92c, security ad66335f66e4f9069, documents a395db52fbae07902, completeness a28ff349622e300a3, texts af93d54d5fe6e2bcc.
Ids wave 2: claims acdeec928cd0672b3, odd a47371924db6309a4, twins a8cfc10abc896a1dc, environments a8467577d91df0219, long-life a06e8c2f196b41bfb.
Old ids: architecture a7c40a1e6edc2f92c, security ad66335f66e4f9069, documents a395db52fbae07902, completeness a28ff349622e300a3, texts af93d54d5fe6e2bcc

## Messages of the lead, taken in

- `--all` is to mean all skills, `--for-all` all programs, `rollback` goes back: in `tasks/agents.md`, `claims.md`, `common.md`.
- Our own skill has had a critic of its own: left out of the views C, T, G. What wave 1 had on it: `own-skill/from-the-wave.md`. His six remarks on README and the answers (`own-skill/report.md`, "For the others") go into `report.md` together with T and C. **To do.**

## Checking

- Wave 1 + overlaps reproduced by me on Windows and WSL: `local/critics/checks/wave1.py` (logs `check1-*.log`). Confirmed S-1, S-4, S-5, A-1, A-2, A-3, T-1, T-4, T-5, T-6, M-1, M-2, M-3/4, M-9 — the harness matched every critic claim tried.
- Waves 2/3 remaining weight-1/2, locally reproducible: `local/critics/checks/wave23.py`, **queued** behind `local/quiet` by `local/critics/tools/when-free.sh` (background task `by1ex3alv`) → `check23-win.log`, `check23-wsl.log`. Covers S-O1, S-R1(stand-in), R-1, N-1, F-1, O-2, O-4, C-1, C-3, W-1, E-1.
- Real-host findings (R-*, S-R1) were run by the critic on GitHub's machines; branches/runs deleted.
- When `check23-*` land: fold the results into `report.md` §1 verification note and §2 marks; nothing else should change unless one does not reproduce.

## The report

`work/critics/report.md` is written (all 3 waves, §2 ordered by part of the program = the weight-1/2 list the lead asked for). Message to the lead sent with the path, the counts and the worst points.

## Left to do

- Let `by1ex3alv` finish (after ~02:30) and fold `check23-*` into the report.
- If any queued finding does not reproduce, move it to §6 "Not taken over" with the reason.
- The tests critic (H) may send a last round; its file is already in.
- Clean up: `local/critics/checks`, `tools`, `logs` stay (useful for the mending); no `try-critics-*` branches of mine remain (the view critics deleted their own). Temporary homes are cleaned by `t.clean()`.
- No push; commits on `next` in the main checkout, `[skip ci]`.
