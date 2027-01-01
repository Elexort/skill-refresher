# State

**0.8.0 is in `main`** since 1 January 2027, 12:02 (`42db2c2`), by the developer's word («0.8.0 можно отправлять после тестов»). No release, no tag, no announcement. Before that it had passed the whole suites on Windows, in WSL with the shell and awk of macOS (1993), and
GitHub's run 53103209068 on all systems, README's commands with Windows Defender on too; the same suites on `main` (53110463232) passed on all systems as well. Before it everything was 0.7.0 (`9999de4`).

**In progress** (0.8.1; the branch `next`, in this checkout):
- **The guards of a computer**: closed on 1 January. What was mended is merged (GitHub's run 53127603522 of the branch had passed); three antiviruses for people at home have nothing against the program; what is left for the release stands in `ROADMAP.md`, `release`. Raw data to measure again: WSL's `/tmp/av` (1.4 GB). The whole report on the antiviruses for people at home, with the licences
  accepted: `local/guards/consumer-report.md`. If the developer brings a result from VirusTotal: take it into account; **which engine said what must not go into the repository**.
- **The proxy**: closed on 1 January, its lines are in README. Decided by the lead: a proxy's password may lie in the start's own temporary folder until the start ends (only the person can read it; their shell's files have it too).
- **The whole suites have to run once more before 0.8.1 goes into `main`**, here on Windows and in WSL with both shells. On `next` with both pieces merged (`63276aa`) GitHub's run 53135344722 goes since 1 January, 15:59.

- `critics`: an agent (Opus) in charge since 1 January, 13:45, in the worktree `~/source/repos/skr-critics`, branch `critics` (`next` with both branches of 0.8.1 merged as they were at 13:50). Brief: `work/critics/brief.md`; it ends with `report.md` beside it. What could be used against somebody it writes into `local/critics/security.md`. When `proxy` and `after-antiviruses` are finished and merged into `next`: tell it, it takes them in.
- **Our own skill for agents**: its critic has reported and is accepted (`work/critics/own-skill/report.md`): the present text is good but long; the new one, `SKILL.md` beside it, is a third shorter, as often right, and closes three gaps. Checked by the lead: every phrase of the program that the text quotes is in both scripts; an edited file in a cloned skill does stop its update. Waiting for the developer (asked on 1 January, 14:50): whether the new text is taken. They were told of the lead's two changes (the critic would have kept the half sentence on installing without updates). On a yes it goes in with `for-all`; then the same critic (or `trial/` beside the report) measures the final text on all situations once more.

## With the developer

**Decided on 1 January, 16:32:**

- The new text of our skill is taken, but it is to be gone through once more: one word for one thing, simpler sentences, nothing that models do right by themselves, yet with the weak ones in mind («вычитай его еще на отсутствие разночтения слов или формулировок, не переусложняй предложений, делай их проще. Не пиши то что модели и сами сделают верно, но учитывай наличие слабых»).
- Both lines for README: yes, done.
- **The history of `next` may be rewritten.** To do when the critics have reported and nobody commits on `next`: a brief of the lead's had a path with the name of the developer's account on this computer (commit `cab6673` of 1 January, 11:10; not in `main`). Rewrite `origin/main..next` with that line changed, push by force, delete all branches that still have it, here and at GitHub.
- Nothing is reported to Huorong or to anybody else outside.
- They will show both scripts to VirusTotal themselves; they have the instruction. Waiting for the result.
- After the pause the whole computer may be used for our runs.

**Their message of 1 January, about 13:35**, in short: nothing is to be handed to the session of `read-page`, they see to it themselves; the skill for agents is offered once a month and not once for all time; a whole wave of critics over 0.8.1, before another project begins to use the program; in 0.8.x mend, add what is missing, polish as far as it goes without real users; 0.9 gathers cases of real use; before 1.0 README is written anew in a session of its own, with a skill for READMEs.
What I made of it, and told them: `ROADMAP.md`. They have confirmed that the way back to the version before and `install` from a collection move from 0.9 to 0.8.x («Переносим»).
Agreed on 1 January, 14:10: how both are to look (`work/way-back-and-collections/design.md`), and that `--all` means skills everywhere, all programs are `--for-all` (`ROADMAP.md`, `for-all`; the critics have been told). Nothing of it is begun before the critics have reported.

Decided before, on 1 January: 0.9 is not begun before they say so; what is mended goes out as 0.8.1, 0.8.2 and so on. Whether 0.8.1 goes into `main` is asked when it is ready.

**`D:\sr-sbml8_o9`**, four empty folders left by a broken-off test: only a person may delete it (Claude Code's own safety check). The developer has been told twice and has the command.

## To look at

- From 3 January, 12:02, or a day later if the start at noon came a minute too early: whether 0.8.0 has come to the developer's computer by itself (they have 0.7.0, unless they have started 0.8.0 from this checkout; `docs/testing.md` says how). Read only.

## Owed

- **A pause for runs on this computer**: another session of the developer measures, since 16:14 on 1 January, to about 17:20. The agents have been told: no suites, chains or containers while the file `local/quiet` exists. To do: delete it when that session says that it is done, or at 17:20 if it has not asked for more; then run the whole suites on `next`. From then on all critics together run at most 14 processes at a time (the developer allows the whole computer; beyond that limits of time fail by chance).
- When no test is running any more: take the leftovers of broken-off tests out of the registry, the keys `HKCU\Software\sr-test-*`, each by its exact name.
- Delete the branch `ready-for-strangers` at GitHub and here: all of it is in `main`. Not at once, a link in the conversation leads to it.
- Rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.
