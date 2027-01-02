# State

**0.8.0 is in `main`** since 1 January 2027, 12:02 (`42db2c2`), by the developer's word («0.8.0 можно отправлять после тестов»). No release, no tag, no announcement. Before that it had passed the whole suites on Windows, in WSL with the shell and awk of macOS (1993), and
GitHub's run 53103209068 on all systems, README's commands with Windows Defender on too; the same suites on `main` (53110463232) passed on all systems as well. Before it everything was 0.7.0 (`9999de4`).

**In progress** (0.8.1; the branch `next`, in this checkout):
- **The guards of a computer**: closed on 1 January. What was mended is merged (GitHub's run 53127603522 of the branch had passed); three antiviruses for people at home have nothing against the program; what is left for the release stands in `ROADMAP.md`, `release`. Raw data to measure again: WSL's `/tmp/av` (1.4 GB). The whole report on the antiviruses for people at home, with the licences
  accepted: `local/guards/consumer-report.md`. VirusTotal, shown there by the developer on 1 January: none of the 51 engines that read such files has anything against either script; an AI's description there takes the `.ps1` for suspicious, for what it does (`local/guards/virustotal.md`; **who said what must not go into the repository**). So the head of both scripts says now what they do to the computer.
- **The proxy**: closed on 1 January, its lines are in README. Decided by the lead: a proxy's password may lie in the start's own temporary folder until the start ends (only the person can read it; their shell's files have it too).
- **The whole suites** run once more, here on Windows and in WSL with both shells, on the state that is to go into `main`: when what the critics' report asks for is mended. Until now: `next` with the proxy and the guards merged has passed GitHub's run 53135344722 in all seven jobs (1 January, 17:24); with `--for-all` and the new text of our skill besides, the suites on Windows (2087), in WSL (2111, with macOS's shell and awk too) and GitHub's run 53149108894 have passed, and that is merged since 1 January, 19:39; GitHub's run of the merged state, 53160341548: six jobs of seven have passed; on `windows-11-arm` the machine fell silent, because Defender takes GitHub's own agent there for a trojan. That is mended (merged since 1 January, 22:16; 8 of 8 machines passed) and is seen with the next whole run.

- **`critics`**: closed, all findings that could be tried here have been seen on both systems (`work/critics/report.md`; the whole of it, with what could be used against somebody, only in `local/critics/`): 12 of weight 1 and 58 of weight 2. Each can be brought about again by `local/critics/tools/check.py local/critics/checks/wave1.py|wave23.py NAME`,
  on the worktree `skr-critics` (`critics`, 0.8.1 before `--for-all`), which stays until the mending is done.
- **The mending** (since 2 January, 01:08): which finding goes where stands in `work/critics/mending/plan.md`, how it is done in `common.md` beside it, what is decided about the findings with S in `local/critics/mending-security.md`. At work, each in a worktree `~/source/repos/skr-<name>` on a branch `mend-<name>`: `memory`, `drift`, `source` (Opus) and, since 02:31, `tests` (Sonnet). `hosts` is merged into `next` since 05:16; its worktree and branch are gone.
  Each has its own reviewer and a whole run on GitHub's machines, then the lead merges; of `tests` the first two commits (A-4, A-15) at once, for the others to use. `computer` after the developer's word on the scheduler; then `answers`, `documents`.
- **What macOS shows when skills are enabled**: found out (`work/critics/macos-messages/report.md`): a message for each, 20 for 20 skills, and they do not go away by themselves.
- The week's allowance of the developer's subscription stood at 58% on 2 January, 01:07, and at 59% at 02:31 with five agents at work; it begins anew on 7 January, 09:00: look at it (`get_usage`) before starting more, and do what weighs most first.

## With the developer

**Decided on 1 January, 16:32:**

- Both lines for README: yes, done.
- **The history of `next` has been rewritten** (16:46): the name of the developer's account is in no commit of it any more, the files are the same. The former commits are still in the branches `try-critics-*` and, here, `critics` (above), and whoever knows a hash can still open one at GitHub: only its support removes them. To tell the developer.
- Nothing is reported to Huorong or to anybody else outside.
- After the pause the whole computer may be used for our runs.

**Their message of 1 January, about 13:35**, in short: nothing is to be handed to the session of `read-page`, they see to it themselves; the skill for agents is offered once a month and not once for all time; a whole wave of critics over 0.8.1, before another project begins to use the program; in 0.8.x mend, add what is missing, polish as far as it goes without real users; 0.9 gathers cases of real use; before 1.0 README is written anew in a session of its own, with a skill for READMEs.
What I made of it, and told them: `ROADMAP.md`. They have confirmed that the way back to the version before and `install` from a collection move from 0.9 to 0.8.x («Переносим»).
Agreed on 1 January, 14:10: how both are to look (`work/way-back-and-collections/design.md`), and that `--all` means skills everywhere, all programs are `--for-all` (done, with the new text of our skill). The way back and the collections are not begun before the critics have reported.

Decided before, on 1 January: 0.9 is not begun before they say so; what is mended goes out as 0.8.1, 0.8.2 and so on. Whether 0.8.1 goes into `main` is asked when it is ready.

**`D:\sr-sbml8_o9`**, four empty folders left by a broken-off test: only a person may delete it (Claude Code's own safety check). The developer has been told twice and has the command.

## To look at

- From 3 January, 12:02, or a day later if the start at noon came a minute too early: whether 0.8.0 has come to the developer's computer by itself (they have 0.7.0, unless they have started 0.8.0 from this checkout; `docs/testing.md` says how). Read only.

## Owed

- **Four questions stand before the developer** since 2 January, 03:12 («Делаем все четыре так, как советую?»); what I advise:
  1. One daily start for all skills in place of one for each (they had wanted one for each, so that one skill can be switched off in the system's scheduler, by its name; there was no interactive mode then). If yes: the piece `computer` begins, with its brief.
  2. A skill that the person has pinned to a version in another installer (`gh skill install --pin`, `npx skills add …#v1.0`): `enable --all` and "Choose all" leave it out and say why; named or chosen by itself it is enabled, and the answer says that it was pinned. If yes: a message to the mender of `source` (N-6).
  3. A folder of skills that is as a whole a link into the person's own git repository (dotfiles): its skills are updated like any others; left alone only if that repository is the skill's own source. Today they are left alone with an untrue reason (N-5).
  4. Hermes Agent sorts its skills into folders by category: look one folder deeper there, by a mark in the list of programs (N-10, C-4).
  Told besides, no answer needed: nobody is chosen as the source if whoever had the version first has removed the skill; private repositories wait until somebody asks; there will be no command that takes a skill out of programs, `disable` is to name the folders.
- **The computer**: since 2 January, 06:50, the session `read-page` runs whole suites here (Windows, then WSL), for about two hours (until 08:50 or so); it writes when they have ended. Until then our agents run single scenarios only, one process each; they have been told, and are to be told when it is over. Afterwards three processes each on Windows, two in WSL (`work/critics/mending/common.md`); while the developer plays or works, fewer in WSL, which cannot be put below normal priority.
- When no test is running any more: take the leftovers of broken-off tests out of the registry, the keys `HKCU\Software\sr-test-*`, each by its exact name.
- Rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.
