# State

**0.8.0 is in `main`** since 1 January 2027, 12:02 (`42db2c2`), by the developer's word («0.8.0 можно отправлять после тестов»). No release, no tag, no announcement. Before that it had passed the whole suites on Windows, in WSL with the shell and awk of macOS (1993), and
GitHub's run 53103209068 on all systems, README's commands with Windows Defender on too. Before it everything was 0.7.0 (`9999de4`).

**In progress** (0.8.1; the branch `next`, in this checkout):
- `antiviruses`: measured, the report is accepted (`work/antiviruses/report.md`; its main claims held against the raw logs). What is changed after it: an agent (Opus) in charge since 1 January, 12:50, in the worktree `~/source/repos/skr-after-av`, branch `after-antiviruses`. Brief: `work/antiviruses/changes/brief.md`; its point 2 and the weekly
  run in point 3 wait for the developer's answers 1 and 3 below: send them to the agent as soon as they come. Raw data to measure again: WSL's `/tmp/av` (1.4 GB).
- `proxy`: an agent (Opus) in charge since 1 January, 11:20, in the worktree `C:/…/source/repos/skr-proxy`, branch `proxy`. Brief: `work/proxy/brief.md`, and what was found out about asking a shell beside it. The sh script only. It pushes its own branch; merging is the lead's.
  Given to it besides at 12:47, from the report on antiviruses: the question to the git host stands in curl's command and not in a file, and no "Broken pipe" where SIGPIPE is ignored.

## With the developer

Their message of 1 January, about 11:00, word for word:

> А мы можем сразу смотреть в терминале адрес при запуске обновления или это будет подозрительно для антивирусов?
> 0.8.0 можно отправлять после тестов
> Антивирусы надо проверить повнимательнее, мы не хотим попасть под ложные срабатывания

Answered: yes, on macOS and Linux, and it is better than keeping the address; that it is a usual way and no open rule of a guard minds it, they have been told. Owed: the outcome of the piece on the proxy.

**Asked on 1 January, 12:53, after the report on antiviruses; waiting:**
1. May the program start PowerShell with the milder key `RemoteSigned` in place of `Bypass`? It gives one suspicion less at every start; it costs that every task is made anew once, and that the old key stays where the home folder is on a network drive. Recommended: yes.
2. May I put free antiviruses (Avast, Malwarebytes, ESET, Huorong, the scanner of Kaspersky and the like) on GitHub's throw-away machines? To install them is to accept their licences, in the developer's name; it seems that no account is needed, and one that wants it is left out. It may come to nothing: some want a restart, which such a machine does not survive. Recommended: yes.
   On a yes: a piece of its own, how is in `work/antiviruses/other-antiviruses.md` (`windows-11-arm`; the scanners first, they need no restart).
3. May GitHub repeat the check with Windows's own antivirus once a week by itself? Free; it writes the developer a mail when something is found. Recommended: yes.
Besides, a minute by hand, if they like: both scripts to VirusTotal (some 70 antiviruses at once), and tell me the result. **Which engine said what must not go into the repository**: VirusTotal's terms.
Told them, no answer needed: Windows's new watch over copied commands is not judged yet (the trial proved nothing, and on their computer the guard is off); a signature and a request to the makers of the rules are left until the release, there is nothing to tell Microsoft, for our command is not refused.

Decided on 1 January: 0.9 is not begun before they say so; what is mended goes out as 0.8.1, 0.8.2 and so on. Whether 0.8.1 goes into `main` is asked when it is ready.

**`D:\sr-sbml8_o9`**, four empty folders left by a broken-off test: only a person may delete it (Claude Code's own safety check). The developer has been told twice and has the command.

## To look at

- GitHub's run on `main` (53110463232), README's commands against the 0.8.0 that is there now.
- From 3 January, 12:02, or a day later if the start at noon came a minute too early: whether 0.8.0 has come to the developer's computer by itself (they have 0.7.0, unless they have started 0.8.0 from this checkout; `docs/testing.md` says how). Read only.

## Owed

- Tell the developer how GitHub's run on `main` ended.
- Delete the branch `ready-for-strangers` at GitHub and here: all of it is in `main`. Not at once, a link in the conversation leads to it.
- Rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.
