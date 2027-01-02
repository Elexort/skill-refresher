# State

**0.8.0 is in `main`** since 1 January 2027, 12:02 (`42db2c2`), by the developer's word («0.8.0 можно отправлять после тестов»). No release, no tag, no announcement. Before that it had passed the whole suites on Windows, in WSL with the shell and awk of macOS (1993), and
GitHub's run 53103209068 on all systems, README's commands with Windows Defender on too; the same suites on `main` (53110463232) passed on all systems as well. Before it everything was 0.7.0 (`9999de4`).

**In progress** (0.8.1; the branch `next`, in this checkout):
- **The mending of what the critics have found** (since 2 January, 01:08): which finding goes where, what is merged and what each piece leaves for others: `work/critics/mending/plan.md`; how it is done: `common.md` beside it; what is decided about the findings with S: `local/critics/mending-security.md`. Each piece has a worktree `~/source/repos/skr-<name>` on a branch `mend-<name>`, its own reviewer and a whole run on GitHub's machines; then the lead merges.
  - Merged into `next`: `hosts` (05:16), `tests` (07:01), `memory` (08:33), `drift` (11:38). The worktrees and reports of the last two stay until what follows is done, and until `answers` and `documents` have used the reports.
  - At work since 10:19: the mender of `memory`, on 20 chains with a broken-off update that were odd on `next` (GitHub's run 53248883657; the jobs were green, for `paths.py` ends with 0 whatever it finds). It runs all `broken-…` groups again on the trial branch `probe-broken`, makes `paths.py` end with 1 for an odd chain, then a whole run that counts for `drift` too.
  - At work since 11:39: the mender of `drift`, taking C-16 back (a folder without its SKILL.md: the person has taken the skill, or switched it off; nothing is put back). Decided by the lead: it is what 0.8.1 does. When it is pushed: merge `mend-drift`, tell `memory` to merge `next` before its whole run.
  - At work: `source` (Opus): it merges `next` into its branch, then a last whole run. Asked at 11:39 how far it is.
  - On GitHub the real hosts are jobs of their own since 11:38 (`--only-real`, `test.yml`): not seen running yet.
  - After that `computer` (if the developer says yes to one daily start), `answers` with the roadmap's `skill-offer` (its brief is ready; begun when `drift` and `source` are merged), `documents`: one at a time, for the week's allowance.
- **The findings themselves**: `work/critics/report.md`; the whole of it, with what could be used against somebody, only in `local/critics/`. Each can be brought about again by `local/critics/tools/check.py local/critics/checks/wave1.py|wave23.py NAME`, on the worktree `skr-critics` (`critics`, 0.8.1 before `--for-all`), which stays until the mending is done; with `SR_OF=<branch>` on another branch.
- **Before 0.8.1 goes into `main`**: the whole suites here on Windows and in WSL with both shells, and GitHub's run without `[skip ci]`, on the state that is to go in; then the developer is asked. The last state seen whole was the one with `--for-all` (1 January: Windows 2087, WSL 2111, GitHub's run 53149108894).
- The week's allowance of the developer's subscription: 58% on 2 January, 01:07; 64% at 05:16; it begins anew on 7 January, 09:00. Look at it (`get_usage`) before starting more, and do what weighs most first.

## With the developer

Decided on 1 January:
- 0.9 is not begun before they say so; what is mended goes out as 0.8.1, 0.8.2 and so on. In 0.8.x mend, add what is missing, polish as far as it goes without real users (`ROADMAP.md`).
- How the way back and the collections are to look: `work/way-back-and-collections/design.md`. Begun when the mending is done.
- Nothing is handed to the session of `read-page`: they see to it themselves. Nothing is reported to anybody outside about antiviruses.
- The history of `next` was rewritten with their word (16:46): the name of their account is in no commit of it any more. Whoever knows the hash of a former commit can still open it at GitHub, which only its support can change: told to them on 2 January.

**`D:\sr-sbml8_o9`**, four empty folders left by a broken-off test: only a person may delete it (Claude Code's own safety check). The developer has been told twice and has the command.

## To look at

- From 3 January, 12:02, or a day later if the start at noon came a minute too early: whether 0.8.0 has come to the developer's computer by itself (they have 0.7.0, unless they have started 0.8.0 from this checkout; `docs/testing.md` says how). Read only.

## Owed

- **Six questions stand before the developer**: the first four since 2 January, 03:12, all six since 08:37 («Делаем все шесть так, как советую?»); what I advise:
  1. One daily start for all skills in place of one for each (they had wanted one for each, so that one skill can be switched off in the system's scheduler, by its name; there was no interactive mode then). If yes: the piece `computer` begins, with its brief.
  2. A skill that the person has pinned to a version in another installer (`gh skill install --pin`, `npx skills add …#v1.0`): `enable --all` and "Choose all" leave it out and say why; named or chosen by itself it is enabled, and the answer says that it was pinned. If yes: a message to the mender of `source` (N-6).
  3. A folder of skills that is as a whole a link into the person's own git repository (dotfiles): its skills are updated like any others; left alone only if that repository is the skill's own source. Today they are left alone with an untrue reason (N-5).
  4. Hermes Agent sorts its skills into folders by category: look one folder deeper there, by a mark in the list of programs (N-10, C-4).
  5. A row "Install the new version now" on a skill's screen while a version waits: it installs it and leaves the wait as it is (F-5, M-3). No new flag: after `--safe-days 0` the answer says how to set the wait back. If yes: into `answers`.
  6. A first installation says how young the thing is, if the repository is younger than 30 days or the version younger than the wait ("This repository was made today"); it forbids nothing (M-9). If yes: into `answers`.
  Told besides, no answer needed: nobody is chosen as the source if whoever had the version first has removed the skill; private repositories wait until somebody asks; there will be no command that takes a skill out of programs, `disable` is to name the folders.
- **The computer** is free since 2 January, 08:50 (our agents know it): three processes each on Windows, two in WSL; while the developer plays or works, fewer in WSL, which cannot be put below normal priority. The session `read-page` writes before its next whole suites, later that day.
- When no test is running any more: take the leftovers of broken-off tests out of the registry, the keys `HKCU\Software\sr-test-*`, each by its exact name.
- Rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.
