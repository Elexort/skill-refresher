# State

**In progress:** the items `second-version` and `less-code`. Version 0.5.0 is in `main`; the repository has been public since 28 December 2026 by the developer's word («Для прогонов можем сделать репозиторий публичным, но не релиз»): no release, no tag, no announcement.

**Version 0.6.0** (the dialogue, the command `install`, clones in "all") is on the branch `dialogue`, where this checkout stands. As far as `7d1ce09` it is built, tested and accepted (`work/second-version/third-round/report.md`; GitHub, all four machines; the chains of events: `work/second-version/paths/`). **Since 30 December, 15:45, the rework is being built on it**, so the scripts in this checkout may be unfinished at any moment: whoever wants to try something takes `7d1ce09` or the last commit that a report names.

## With the developer

**Decided on 30 December, 15:38** (`work/second-version/menu/developer.md`, the twenty-third answer): the rework and all that is planned for this version is done now. What is not a dialogue is tried by me and the agents; the developer looks only at the interactive mode, once, when the version is finished. That is for this version, not a standing rule.

**The site's own log for the wait: agreed** (30 December, 15:53, the twenty-fourth answer): asked once when a version is first seen; our own record of the day stays for what is left of the wait and for sites without a log. I found then that the log is asked for two moments only today, so a version withdrawn in between and published again would pass for old; that is closed with it, and I have told them. It is in the
builder's brief, the rule in `CLAUDE.md` is changed. **Nothing waits for their answer now.**

**When they look at the dialogue, tell them again:** not to choose `browser-use` before its program is updated (0.13.10 is installed, the skill of December is for 1.0; `browser-use --update`); "Choose all" takes it, and `read-page` too, their own clone, which git updates two days after a new version; `unity-cli` is not found, as it should be; `pdf` of `anthropics/skills` as a skill to install; `uninstall` takes it all back.
If they turn `browser-use` off and on while GitLab refuses, the program may ask where to update it from. That is by the rule: its newest version is of 9 December, and a repository on GitLab that is older gave no answer. The command: `powershell -ExecutionPolicy Bypass -File` with the full path of `skill-refresher.ps1` in this checkout, in a `powershell` block of its own.

**To ask later:**
- When they read README, at the end: whether its words about hacked skills ("With protection") are to be softened too, as they wanted in the dialogue; whether "One tiny file" may stay (their words, when a script had 110 KB; now 251 and 279).
- **May 0.6.0 go into `main`?** Only when all of the above is through and they have looked at the dialogue. I promised: «Пока вы его не посмотрите, пользователям 0.6 не отправлю».

## The rework

What has to go and is not certainly the author's moves to the folder for temporary files, with a note in the skill's folder; the critic's steps; `one-way-to-find`; `loose-ends`. The briefs hold all that is decided.

- **All of it is in**, `99791ea` (30 December, 21:26), by the agent `ad59e1c0c63ee9fc2` (the critic, Opus), `work/less-code/rework/brief.md`, `plan.md`, its `state.md`. Linux whole without a failure; Windows by scenarios. I have read what moves, replaces and deletes, the state, the versions, the wait and the clones in the sh script.
- **All mends are in, `2628a38`** (31 December, 01:30): both parts of the review, the wait, the tester's finds 0 and 1. Read by me in sh, accepted. GitHub, run 52837249751: Ubuntu, macOS 15 and 26, Windows, about 1510 checks each, no failure; the job `defender` too. Codeberg did not answer in the night, so its part of `tests/real.py` may have been passed over: look at it in the last run.
- **The wait and another main branch:** GitHub's `HEAD@{…}` is HEAD's own log and tells of the former main branch for the time before a switch (`docs/research.md`); GitLab's list goes by the name of the branch. So the state keeps the name of the main branch (`main`), and with another name the wait starts from now. The developer knows.
- **The reviewer** is through: `review-3.md` (31 December, 04:30). One serious find, brought by the mends, in both scripts: a clone that was broken off at one certain place never goes on (nothing is lost). It is not needed again unless something large changes.
- **The builder**, the agent `ad59e1c0c63ee9fc2`, since 04:45: its last batch, `review-3.md` 1, 3, 5 and a sentence for 2 (4 not taken), then (8), the long lines, as a commit of its own that is proved by machine to change nothing; pushes both, waits for GitHub, reports.
- **The chains:** the agent `aa74200665d69825e`, `work/less-code/rework/chains/`: hours of runs on `2628a38` without a find for the builder; its 4 to 8 stay. Still going: a sample on Windows, a file that becomes a folder and half a file in a clone, 50 random orders with them on the builder's next commit. Reports once.
- **Then, by me:** read the diff of the last batch; the rehearsal with the real hosts on it; the run at GitHub; the message for the look at the dialogue.
- Left as it is: an edited copy of the latest version beside an unedited old one goes as a whole with `add` and stays with `install`, for `add` must not read a text that may have to wait; an unedited copy that a program has only through a link does not count.
- **To tell the developer:** `D:\sr-sbml8_o9` on their computer is left from a broken-off test, four empty folders in it; Claude Code's own safety check lets only a person delete it.
- **Windows Defender** took README's command for people for a trojan when it was typed into the command prompt or started from Git Bash (`docs/research.md`). Since `b746a77` it is `powershell -NoProfile -Command "…"` everywhere, which passed from all of them. The developer knows.
- Decided by me on the tester's findings, README says so now: a copy is also held against the one that lies unedited in another program; by an address the latest version comes at once in the place of an edited copy too (the tester's finding 0: such a copy can only be told by the text of the latest version, and what waits must not be downloaded). After a break nobody says any more from which source the skill was before (`docs/folders.md`).
- Told the developer on 30 December, 19:25: the command that takes back is still given in one case, where the skill was kept up to date from another source, for then only its own files go and nothing of it lies in Temp (they were told that there would be none).
- Findings go to the builder in one batch each time. The long lines are broken in the very last commit. Then the whole suite here and at GitHub.
- The rehearsal with the real hosts on a copy of the developer's skills, every command that is not a dialogue: done on 30 December at 21:57 on what is now `484f5a2`, all as it should be; once more after the last mends. `ARCHITECTURE.md`, `docs/folders.md`, and the new `docs/dialogue.md` and `docs/program.md` are written for `99791ea`: hold them against the last mends.

## After their yes to `main`

Before they read them, bring `work/second-version/dialogue-ru.md` and `readme-draft-ru.md` in line: the second is that of 29 December, without moving, the site's log and what `add` does with an address. Merge, push, look at GitHub's run (the commands of README for `install` run against the real `main` there for the first time) and at its bar of languages (the two scripts only: `.gitattributes`), delete the branch, tell them the command from README.
Then close `second-version` and `less-code`: move what is lasting out, delete the folders, `local/npx-skills` and `%TEMP%\answers` with them. Next is `first-real-use`, on the developer's word.

**Owed:** rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.

**I have installed or scheduled nothing on the developer's computer.** What they turn on at the trial is theirs.
