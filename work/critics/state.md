# State of the wave of critics

Written by whoever is in charge of the wave. Brief: `brief.md`. What every critic is told: `tasks/common.md` (and `tasks/github.md`); each view's task: `tasks/<view>.md`. Tools for copies and whole runs: `local/critics/tools/` (`take.py`, `suite.py`, `suite-wsl.sh`), logs: `local/critics/logs/`. The critics' temporary folders are deleted; what they will need again when woken is in `local/critics/tools/long-life/` (a year of starts, load) and `local/critics/tools/slips-of-tests/` (faults put in on purpose: read `READ_FIRST.txt` there).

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
Ids wave 3: first-time a0a5a1fd66145f188, agents af9462c677889fa44, real-skills a02530c6d80c5963d, neighbours a0c9796873652c77c, tests a11823e33abaa6b1f.

## Messages of the lead, taken in

- `--all` is to mean all skills, `--for-all` all programs, `rollback` goes back: in `tasks/agents.md`, `claims.md`, `common.md`.
- Our own skill has had a critic of its own: left out of the views C, T, G. What wave 1 had on it: `own-skill/from-the-wave.md`. His six remarks on README and the answers (`own-skill/report.md`, "For the others") are in `report.md` §2, answers.

## Checking

- Wave 1 + overlaps reproduced by me on Windows and WSL: `local/critics/checks/wave1.py` (logs `check1-*.log`). Confirmed S-1, S-4, S-5, A-1, A-2, A-3, T-1, T-4, T-5, T-6, M-1, M-2, M-3/4, M-9 — the harness matched every critic claim tried.
- The rest of weight 1 and 2 that can be made here: `local/critics/checks/wave23.py` (33 checks; it refuses to start a script that is not turned to the stand-in), queued behind `local/quiet` by `local/critics/tools/when-free.sh`, started in the background -> `local/critics/logs/check23-win.log`, `check23-wsl.log`, each ending with `EXIT n`. None of it has run yet: a check that prints nothing of use may be at fault itself, so mend and repeat it before a finding is called not reproduced.
- Not repeated by me, seen by the critic on GitHub's machines or in containers: R-3 to R-8, R-10, E-2, E-3 (by reading: `XDG_RUNTIME_DIR` stands nowhere in the sh script), H-1 to H-8.

## The report

Taken over by the lead, who cuts the mending from its §2 and §8. Two copies: `report.md` here names S-1, S-2, S-3, S-4, S-5, S-O1, S-R1, S-T1 by number only; `local/critics/report.md` is the whole text. What is changed in one is changed in the other, but for these.

## Left to do

- When `check23-*.log` are there: fold the results into both reports (the marks "[queued]" and the sentence in §1), what did not reproduce into §6 with the reason; commit by name, `[skip ci]`, no push, the diff looked over for what the private ones are about.
- Then tell the lead in a few lines what did not reproduce or has another weight, and close. No mending; whoever mends wakes the critics through the one in charge.
- After the quiet: delete `/tmp/critics-tests` in WSL.
