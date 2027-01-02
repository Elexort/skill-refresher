# For everyone who mends what the critics found

Fifteen critics have looked at 0.8.1 (`work/critics/report.md`, one file for each view beside it). What they found is mended before other people begin to use the program. You have one part of it: the brief in your folder
beside this file says which findings are yours and what is decided about them. This file says how the work is done. Given by the lead.

## Where

- A worktree and a branch of your own, `~/source/repos/skr-<your folder's name>`, branch `mend-<name>`, made for you from `next`. The shell starts in the main checkout (`~/source/repos/skilldir-refresh`): begin every command with a
  `cd` into your worktree. In the main checkout you write nothing but `work/critics/mending/<name>/` (your `state.md`, your `report.md`) and, where your brief says so, `local/`.
- The tools that are not in git lie in `local/` of your worktree: `fast.py`, `on-copy.py`, `test-in-wsl.sh`, `bash-3.2`, `original-awk`. `CLAUDE.local.md` of the main checkout, which you have been given, says what each does; its paths hold for the main checkout.
- Up to four others mend other functions of the same two scripts at the same time. Keep to yours. Where you have to touch another's, make the change as small as it can be and name it in the report.

## The one thing that must not happen

The section of this name in `work/critics/tasks/common.md` holds for you word for word: nobody starts the program with the real home folder, nor touches the developer's own copy, their skills, their registry or their scheduler.
The recipe for a made-up home stands there too. The real git hosts are not asked from this computer.

## How a finding is mended

1. Read its entry in `work/critics/<view>.md` (search for `**A-1 `; the letter tells the view: A architecture, C claims, D documents, E environments, F first-time, G agents, H tests, L long-life, M completeness, N neighbours,
   O odd, R real-skills, T texts, W twins). Those with S are in `local/critics/security.md` of the main checkout.
2. Bring it about first, on both scripts, as the entry says. What cannot be brought about is not mended but reported.
3. Look for the cause, and for the simplest rule that takes it away. "What to do" in an entry is a proposal of somebody who has not built it: take it, or find a better one. One general rule is better than several special cases, and a
   mend that takes code away is better than one that adds: the scripts have 4,600 and 4,900 lines already. Findings with one cause get one mend.
4. Both scripts, the same parts at the same places with the same comments. The rules in `CLAUDE.md` and the mechanisms in `ARCHITECTURE.md` hold. Read the document on your part in `docs/` before you change anything, and change it together with the code.
5. A check that fails without your mend: a scenario in `tests/test.py`, or a chain in `tests/paths.py` where events follow one another (nearly every fault of this program was found by chains). Before you call a mend done, think through what else
   can happen before, during and after it: a start that is killed, a host that is silent, a version that waits, `disable` meanwhile, a clone, a copy that was edited.
6. What a person reads (answers, the dialogue, the note): plain short sentences in the words that the program uses already, true in every case in which they come. List every new or changed one in your report, as it stands on the screen.

Weights 1 and 2 are mended. Of 3 and 4, what costs little where you are at work anyway; what you leave, name with the reason in a line.

## What you do not change

`README.md`, `SECURITY.md`, `CHANGELOG.md`, `skills/`, `VERSION`: write into your report which sentence there is no longer true, or has never been, and what it should say. Nor the promises to users, the commands and flags, the choice of what the dialogue
asks, unless your brief says so: ask. A narrow sign by which the program would decide something about a skill or a computer: ask first, as `CLAUDE.md` says.

## Trying and testing

- **While the file `local/quiet` exists in the main checkout nothing at all runs on this computer** but git, `gh`, reading and writing: somebody measures seconds here (until about 02:30 on 2 January; it can come again). Look before each run.
- On this computer: single scenarios and small trials, at most three processes of tests at a time on Windows, always by `python -X utf8 local/fast.py …`, and at most two in WSL. No windows, no sound. Whatever fails by a limit of time is repeated alone before it counts.
- **Whole suites run on GitHub's machines**: push your own branch `mend-<name>` (this alone; never `next`, `main` or a tag). A push whose last commit has `[skip ci]` in its first line starts nothing; without it some twenty jobs start (the suite is cut into parts, `--part`) and take about an hour. At most five macOS
  machines work at once for all of us: one whole run when your part is finished, another after the review's mends, not one for each commit. `gh run view <id> -R Elexort/skill-refresher --json status,conclusion,jobs`; a job's log by
  `gh api --allow-escape-sequences "repos/Elexort/skill-refresher/actions/jobs/<id>/logs"`. Look how many checks passed (`ok`), failed (`FAIL`) and were left out (`skip`), not only at the colour.
- With the sh script also once with the shell and the awk of macOS (`local/bash-3.2`, `local/original-awk`; `CLAUDE.local.md` has the command).
- Temporary files in a new folder whose name begins with your part's name (`scratchpad/<name>-…`), your reviewer's too; look first that it is not there yet. Delete at the end only what you have made, by exact paths: a folder with a common name (`review/`) was shared by two without their knowing, and one deleted the other's.

## Git, and what must not be in it

- Commit as you go, in pieces that can be read, by name (`git commit -- <paths>`), in English, with the line `Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>` at the end (the name of your own model).
- The repository is public. No names of people, no paths with a user's name, no computer's name, no keys. Look through what you are about to push.
- **Of the findings with S a commit, a comment or a test says what holds now, not how somebody could have been attacked.** Their description stays in `local/critics/` of the main checkout.

## When you are done

1. A separate agent reviews the whole change (`general-purpose`, your own model, `effort` high): it gets this file, your brief, the findings and the diff, not your opinion of it. It judges whether each finding is really gone (by its own trial), what else the
   change breaks, whether it goes by the mechanisms, whether there was a plainly simpler way. What it finds is mended and looked at once more by the same one.
2. `next` is merged into your branch, the conflicts are solved, and then comes the last whole run. All jobs pass, or the report says why one did not and that it has nothing to do with you.
3. `work/critics/mending/<name>/report.md` in the main checkout: for each finding in one or two lines: mended how, seen how (what was run, where), or why not. Then whatever `CLAUDE.md` of this computer asks of a worker's report: above all changed texts for people, sentences of README
   and SECURITY.md that are no longer true, lines for `ARCHITECTURE.md`, what the review found and was not accepted, what you are not sure of. Keep it short. Do not merge into `next`: the lead does.
4. Your last message: the path of the report and, in at most ten lines, what the lead has to know or decide.

Keep `work/critics/mending/<name>/state.md` up to date as you go: what is done, what is in hand, what is left. You may be stopped at any moment, and go on from it. Ask all your questions at once, after doing whatever does not depend on the answers.
