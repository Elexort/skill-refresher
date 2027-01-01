# State

**0.8.0 is in `main`** since 1 January 2027, 12:02 (`42db2c2`), by the developer's word («0.8.0 можно отправлять после тестов»). No release, no tag, no announcement. Before that it had passed the whole suites on Windows, in WSL with the shell and awk of macOS (1993), and
GitHub's run 53103209068 on all systems, README's commands with Windows Defender on too; the same suites on `main` (53110463232) passed on all systems as well. Before it everything was 0.7.0 (`9999de4`).

**In progress** (0.8.1; the branch `next`, in this checkout):
- `antiviruses`: measured (`work/antiviruses/report.md`), and what follows from it done, accepted and merged into `next` on 1 January, 15:59: `RemoteSigned` in place of `Bypass`, a plain sentence where PowerShell is restricted, the job `defender` stricter, on a real Windows 11 (ARM) too and every Monday by itself (only once it is on `main`). GitHub's run 53127603522 of the branch had passed.
  Raw data to measure again: WSL's `/tmp/av` (1.4 GB).
  **Free consumer antiviruses on GitHub's machines**: an agent (Opus) in charge since 1 January, 13:20. Brief: `work/antiviruses/consumer/brief.md`; it ends with `report.md` beside it, commits on `next` and does not push. What a licence forbids to publish it says in its last message only.
- `proxy`: done, accepted and merged into `next` on 1 January, 15:50; suites in WSL with both shells, ten groups of chains and GitHub's run 53126304013 have passed. Left: the lines for README (below, they wait for the developer's word), then close the item in `ROADMAP.md` and delete `work/proxy/`. **The whole suites have to run once more on `next`**, which has both now: GitHub's run since 1 January, 15:59; here on Windows and in WSL (both shells) when the pause is over.
  Decided by the lead: a proxy's password may lie in the start's own temporary folder until the start ends (only the person can read it; their shell's files have it too).

- `critics`: an agent (Opus) in charge since 1 January, 13:45, in the worktree `~/source/repos/skr-critics`, branch `critics` (`next` with both branches of 0.8.1 merged as they were at 13:50). Brief: `work/critics/brief.md`; it ends with `report.md` beside it. What could be used against somebody it writes into `local/critics/security.md`. When `proxy` and `after-antiviruses` are finished and merged into `next`: tell it, it takes them in.
- **Our own skill for agents**: its critic has reported and is accepted (`work/critics/own-skill/report.md`): the present text is good but long; the new one, `SKILL.md` beside it, is a third shorter, as often right, and closes three gaps. Checked by the lead: every phrase of the program that the text quotes is in both scripts; an edited file in a cloned skill does stop its update. Waiting for the developer (asked on 1 January, 14:50): whether the new text is taken. They were told of the lead's two changes (the critic would have kept the half sentence on installing without updates). On a yes it goes in with `for-all`; then the same critic (or `trial/` beside the report) measures the final text on all situations once more.

## With the developer

Their message of 1 January, about 11:00, word for word:

> А мы можем сразу смотреть в терминале адрес при запуске обновления или это будет подозрительно для антивирусов?
> 0.8.0 можно отправлять после тестов
> Антивирусы надо проверить повнимательнее, мы не хотим попасть под ложные срабатывания

Answered: yes, on macOS and Linux, and it is better than keeping the address; that it is a usual way and no open rule of a guard minds it, they have been told.

**Waiting for the developer since 1 January, 15:52:**

1. Whether the new text of our skill is taken (above).
2. Whether these lines go into README, "Technical details", at the end of "When it updates" (shown in Russian): "Works through a proxy too. On Windows the system's settings are used. On macOS and Linux it is enough to use any command of the program once in a terminal that knows the proxy (`https_proxy` and the like): from then on, when nothing comes directly, the program asks your shell for the address. It does not keep a password that stands in it."
3. Whether README gets a sentence on restricted PowerShell, where it names the systems (shown in Russian): "If your company restricts PowerShell (App Control, AppLocker), the program cannot work there." README's command shows only PowerShell's own error there.
4. Whether the history of `next` may be rewritten before 0.8.1 goes into `main`: a brief of the lead's had a path with the name of the developer's account on this computer (commit of 1 January, 11:10; out of the files since 15:50, not in `main`). To do on a yes: when no agent works on `next` any more, rewrite `origin/main..next` with that line changed, push by force, delete the old branches that still have it.

**Decided on 1 January, about 13:10 («Берем все три»)**, after the report on antiviruses: PowerShell is started with `RemoteSigned` in place of `Bypass`; free antiviruses may be put on GitHub's throw-away machines and their licences accepted there in the developer's name, none that wants an account; GitHub repeats the check with Windows's own antivirus once a week (a mail comes to the developer when something is found).
Besides, a minute by hand, if they like: both scripts to VirusTotal (some 70 antiviruses at once), and tell me the result. **Which engine said what must not go into the repository**: VirusTotal's terms.
Told them, no answer needed: Windows's new watch over copied commands is not judged yet (the trial proved nothing, and on their computer the guard is off); a signature and a request to the makers of the rules are left until the release, there is nothing to tell Microsoft, for our command is not refused.

**Their message of 1 January, about 13:35**, in short: nothing is to be handed to the session of `read-page`, they see to it themselves; the skill for agents is offered once a month and not once for all time; a whole wave of critics over 0.8.1, before another project begins to use the program; in 0.8.x mend, add what is missing, polish as far as it goes without real users; 0.9 gathers cases of real use; before 1.0 README is written anew in a session of its own, with a skill for READMEs.
What I made of it, and told them: `ROADMAP.md`. They have confirmed that the way back to the version before and `install` from a collection move from 0.9 to 0.8.x («Переносим»).
Agreed on 1 January, 14:10: how both are to look (`work/way-back-and-collections/design.md`), and that `--all` means skills everywhere, all programs are `--for-all` (`ROADMAP.md`, `for-all`; the critics have been told). Nothing of it is begun before the critics have reported.

Decided before, on 1 January: 0.9 is not begun before they say so; what is mended goes out as 0.8.1, 0.8.2 and so on. Whether 0.8.1 goes into `main` is asked when it is ready.

**`D:\sr-sbml8_o9`**, four empty folders left by a broken-off test: only a person may delete it (Claude Code's own safety check). The developer has been told twice and has the command.

## To look at

- From 3 January, 12:02, or a day later if the start at noon came a minute too early: whether 0.8.0 has come to the developer's computer by itself (they have 0.7.0, unless they have started 0.8.0 from this checkout; `docs/testing.md` says how). Read only.

## Owed

- **A pause for runs on this computer** since 15:31 on 1 January: another session of the developer needs about an hour of a quiet machine. The agents have been told: no suites, chains or containers while the file `local/quiet` exists. To do: write to that session when the runs that were going on have ended; delete the file when it says that it is done, at the latest an hour and a half after the quiet began. From then on all critics together run at most 8 processes at a time.
- When no test is running any more: take the leftovers of broken-off tests out of the registry, the keys `HKCU\Software\sr-test-*`, each by its exact name.
- Delete the branch `ready-for-strangers` at GitHub and here: all of it is in `main`. Not at once, a link in the conversation leads to it.
- Rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.
