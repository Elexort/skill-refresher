# State

**0.8.0 is in `main`** since 1 January 2027, 12:02 (`42db2c2`), by the developer's word («0.8.0 можно отправлять после тестов»). No release, no tag, no announcement. Before that it had passed the whole suites on Windows, in WSL with the shell and awk of macOS (1993), and
GitHub's run 53103209068 on all systems, README's commands with Windows Defender on too; the same suites on `main` (53110463232) passed on all systems as well. Before it everything was 0.7.0 (`9999de4`).

**In progress** (0.8.1; the branch `next`, in this checkout):
- **The mending of what the critics have found** (since 2 January, 01:08): which finding goes where, what is merged and what each piece leaves for others: `work/critics/mending/plan.md`; how it is done: `common.md` beside it; what is decided about the findings with S: `local/critics/mending-security.md`. Each piece has a worktree `~/source/repos/skr-<name>` on a branch `mend-<name>`, its own reviewer and a whole run on GitHub's machines; then the lead merges.
  - Merged into `next`: `hosts` (05:16), `tests` (07:01), `memory` (08:33, its second round 18:43), `drift` (11:38, and its last word on folders without a SKILL.md at 13:41), `source` (16:39), `computer` (18:00). The worktrees and reports of the last four stay until what follows is done, and until `answers` and `documents` have used the reports.
  - At work since 18:44: `answers` (Opus) with the roadmap's `skill-offer`, worktree `~/source/repos/skr-answers`: the structure first, reviewed apart, then the texts. All merges are in, nobody else changes the scripts.
  - `documents` (Opus), worktree `~/source/repos/skr-documents`, branch `mend-documents` (9aefe54), **not pushed**: its first step is done, reviewed and accepted (report and `for-the-developer.md`, both in `work/critics/mending/documents/` of this checkout). README, SECURITY.md and CHANGELOG go into `next` only when the developer has agreed. `ARCHITECTURE.md`, the map and `docs/` of it are in `next` since 18:01, as a commit of their own: merge the branch later as usual. Its second step begins when `answers` is merged.
  - For `answers` besides: `install` of a version younger than the wait leaves the copy of another program old until the next check if only `SKILL.md` changed (both scripts, 0.8.1 too; recipe `work/critics/mending/documents/young-version.py`).
  - For `answers` besides, decided by the lead on 2 January, 18:47, and told to the developer in the next message: the dialogue always waits, at the first enabling too; further programs get the version that the other places have, and a newer one goes on waiting (until now a version half a day old came at once into all places, though the person had just chosen to wait). Recipe: `work/critics/mending/answers/which-version-comes.py`. If it takes a mechanism of its own, it goes with `way-back-and-collections`.
  - The whole run of `next` with all six pieces in it, on 52b81d5: GitHub's 53312394190, 2 January, 18:43–19:44. No check failed (Ubuntu 3026, macOS-latest 3030, Windows 2936 on both, with an old curl 756; the real hosts, Defender). One job got no machine, `macos-15`, part 1 of 2: started again at 19:46.
  - The agents, to be written to after a break: `memory` aaad6ed4480104218, `computer` af1b575279cfb7a04, `answers` a94fb210312aa84ef, `documents` a45567ac4aa16c633.
  - The reports of the pieces lie in `work/critics/mending/<name>/report.md` of this checkout and not in git: they name gaps that are left open.
- **The findings themselves**: `work/critics/report.md`; the whole of it, with what could be used against somebody, only in `local/critics/`. Each can be brought about again by `local/critics/tools/check.py local/critics/checks/wave1.py|wave23.py NAME`, on the worktree `skr-critics` (`critics`, 0.8.1 before `--for-all`), which stays until the mending is done; with `SR_OF=<branch>` on another branch.
- **Before 0.8.1 goes into `main`**: the whole suites here on Windows and in WSL with both shells, and GitHub's run without `[skip ci]`, on the state that is to go in; then the developer is asked. On this computer the last state seen whole was the one with `--for-all` (1 January: Windows 2087, WSL 2111).

## With the developer

Decided on 2 January, about 11:50:
- Each skill keeps a task of its own in the scheduler. macOS's message comes only when a skill is enabled, and that is well; 500 MB on Windows while no host answers is acceptable for now.
- "All" leaves out a skill that is pinned in another installer. A folder of skills that is a link into the person's git repository is updated.
- `enable` always waits, `install` never does («если вызывается enable то безопасное время всегда, если вызывается install то форсированное скачивание\обновление сразу. Можем обсудить»). No "install now" in the dialogue, no sentence on how young a first installation is.
- Hermes Agent and all others: nothing is searched in subfolders; `install` says so if a skill of this name lies one folder deeper (in `computer`). "Install into other programs" in the dialogue keeps the version that the others have, and a newer one goes on waiting (in `answers`).
- The limits of the subscription are not the lead's to watch: «За лимитами подписки тебе следить не нужно, их контролирую я, в какие дни сконцентрировать работу на неделе».

Decided on 1 January:
- 0.9 is not begun before they say so; what is mended goes out as 0.8.1, 0.8.2 and so on. In 0.8.x mend, add what is missing, polish as far as it goes without real users (`ROADMAP.md`).
- How the way back and the collections are to look: `work/way-back-and-collections/design.md`. Begun when the mending is done.
- Nothing is handed to the session of `read-page`: they see to it themselves. Nothing is reported to anybody outside about antiviruses.
- The history of `next` was rewritten with their word (16:46): the name of their account is in no commit of it any more. Whoever knows the hash of a former commit can still open it at GitHub, which only its support can change: told to them on 2 January.

**`D:\sr-sbml8_o9`**, four empty folders left by a broken-off test: only a person may delete it (Claude Code's own safety check). The developer has been told twice and has the command.

## To look at

- From 3 January, 12:02, or a day later if the start at noon came a minute too early: whether 0.8.0 has come to the developer's computer by itself (they have 0.7.0, unless they have started 0.8.0 from this checkout; `docs/testing.md` says how). Read only.

## Owed

- With README's texts ask the developer for two rules of `CLAUDE.md`: in place of "After a push look at the result of the tests on the three systems": "A script goes into `main` only after the tests have passed on the three systems on a branch: everybody's copy takes it from there. After the push look at the result once more." And at `CHANGELOG.md`: "A version that only mends says so in one sentence, without naming the faults."
- Tell them with README's texts that getting a new version at once by `install` moves away every file of the skill that they have edited, while `--safe-days 0` moved only those that the author had changed too.
- **Tell the developer when the computer may be restarted** (their word of 2 January, before 13:01: «перед тем как отдать мне тексты README и затем проверки фоновая работа будет доделана, я перезагружу машину. Не тороплю»; and at 13:02: «Проверки можно оставить после README, будем делать уже на перезагруженной машине»). So, in this order: all pieces are merged, each with its own whole run on GitHub; no agent is at work and nothing of ours runs in the background, here and in WSL; everything needed afterwards is committed or in `local/`, not in the scratch folder. Then README's texts in Russian go to them, and the first line says that it may be restarted. The whole suites on this computer (Windows, WSL with both shells) run after the restart, when they write again.
- **The computer** is free again since 2 January, 17:27 (our agents know it): three processes each on Windows, two in WSL; while the developer plays or works, fewer in WSL, which cannot be put below normal priority. The session `read-page` writes before its next whole suites, tonight or on 3 January.
- When no test is running any more: take the leftovers of broken-off tests out of the registry, the keys `HKCU\Software\sr-test-*`, each by its exact name.
- Rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.
