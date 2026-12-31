# State

**In progress:** the items `second-version` and `less-code`. Version 0.5.0 is in `main`; the repository has been public since 28 December 2026 by the developer's word («Для прогонов можем сделать репозиторий публичным, но не релиз»): no release, no tag, no announcement.

**Version 0.6.0** (the dialogue, the command `install`, clones in "all", the rework) is on the branch `dialogue`, where this checkout stands. It was finished with `3bb31de` (31 December, 06:36); since then only the commands have changed by the developer's remarks on README (below).

## With the developer

**README is through.** All their remarks of 31 December are in (`bf5c569`), they have read it again: «Остальное по ридми ок» (`work/second-version/menu/developer.md`, answers 25 and 26). GitHub, run 52941458706 on that commit: through on 31 December at 14:28, see its end there.

**They have begun to look at the dialogue** (31 December, about 14:10): they installed the program themselves from this checkout and turned `exa-search` on, with a wait of 1 day. It lay already in all four programs that were found (Universal, Claude Code, Antigravity, LM Studio), so nothing was added, and the program did not say so. This installation is theirs: do not change it.
When the change below is in, they look again and say whether 0.6.0 may go into `main`. The question, word for word: «Когда посмотрите: отправляем 0.6.0 в основную ветку или сначала что-то поправить?» I promised: «Пока вы его не посмотрите, пользователям 0.6 не отправлю».

**Decided by them on 31 December:** the dialogue does not install a skill from scratch: a person copies it once into the folder of any program, and the dialogue brings it into the others. `enable` without questions stays with the programs that have the skill. A row of the list of skills names the programs that have it, in brackets, and ends with one green word if its updates are enabled: `2) exa-search (Universal, Claude Code, Antigravity) ENABLED`. The question about programs is one, in look and in code, for the dialogue and for `install`.

**Agreed on 31 December, about 14:35** (the twenty-seventh answer): the one question about programs, as proposed, and more: `enable` and `disable` take the place of `add` and `remove`, the state is called enabled or disabled everywhere, a row ends with a green `ENABLED` (not `auto`), `installed` is blue where a copy is not updated. A program counts by its folder alone, for whether it is still installed cannot be told
for certain without code for each; every program that is updated is named (on the developer's: `browser-use` also in OpenClaw, OpenCode, GitHub Copilot and Cursor). No command may begin to ask that did not before.
**In work since 14:48** by the agent `ad59e1c0c63ee9fc2`, in this checkout: `work/second-version/programs/brief.md`, its `state.md` and `report.md` beside it; it starts the reviewer itself and commits, I push. The number becomes 0.6.1, or the developer's computer would go on with its copy of 0.6.0. README and its Russian text are mine and are changed already.
**The question itself is stopped again** (the twenty-eighth answer, about 15:00; the agent knows, and goes on with all the rest): the developer asks what follows from installing into one more program, and proposes one screen for enabling and installing, with every program to be chosen by its number. Proposed by me, waiting for their yes; the last line was «Делаем один экран с таким текстом?»:
- Yes to one screen whose text says both; no to a switch for each program. Updates are enabled for a skill as a whole, wherever it lies, and a copy that turns up later is found and updated by itself. With a switch for each, whoever types only the new program leaves the old ones without updates; with several skills a number would mean "enable" and "install what is missing" at once; and where a program has only a link to the shared folder (`npx skills` does it so, `read-page` here) there is nothing to switch.
- What is installed is enabled at once, and the question says so: "Updates of exa-search will be enabled where it is installed: Universal, Claude Code." / "Where else to install it and enable updates?" ("are enabled" if they are). No rows without a number: below stand only programs that can be chosen, "Choose all", "Nowhere else".
- A copy that is not updated because it is another skill of the name or changed by hand has a number, and the row says that it will be replaced; not chosen, it stays and is named at the end. Without a number, with the reason, only what is never touched, such as a git folder with changes that are not pushed.
- `install` has the same screen; for a skill that is nowhere yet: "Where to install exa-search and enable updates?", without the first line and "Nowhere else".
After their yes: section 4 of the brief is written anew, README's words are looked at again, the agent is told.
Then: accept it, push, GitHub's run, try every command in a real terminal once myself, grep for the old words; show the developer the new screens, and tell them what has changed in README since they read it (the commands, the interactive mode, "What it updates", "When it updates"). They look at the dialogue again.

**Decided on 30 December, 15:38** (`work/second-version/menu/developer.md`, the twenty-third answer): the rework and all that is planned for this version is done now. What is not a dialogue is tried by me and the agents; the developer looks only at the interactive mode, once, when the version is finished. That is for this version, not a standing rule.

**The site's own log for the wait: agreed** (30 December, 15:53, the twenty-fourth answer): asked once when a version is first seen; our own record of the day stays for what is left of the wait and for sites without a log. I found then that the log is asked for two moments only today, so a version withdrawn in between and published again would pass for old; that is closed with it, and I have told them. It is in the
builder's brief, the rule in `CLAUDE.md` is changed.

**When they look at the dialogue, tell them again:** not to choose `browser-use` before its program is updated (0.13.10 is installed, the skill of December is for 1.0; `browser-use --update`); "Choose all" takes it, and `read-page` too, their own clone, which git updates two days after a new version; `unity-cli` is not found, as it should be; `pdf` of `anthropics/skills` as a skill to install; `uninstall` takes it all back.
If they turn `browser-use` off and on while GitLab refuses, the program may ask where to update it from. That is by the rule: its newest version is of 9 December, and a repository on GitLab that is older gave no answer. The command: `powershell -ExecutionPolicy Bypass -File` with the full path of `skill-refresher.ps1` in this checkout, in a `powershell` block of its own.

**To ask later:**
- Whether README's words about hacked skills ("With protection") are to be softened too, as they wanted in the dialogue: they have read them on 31 December and said nothing, so no question is needed. Whether "One tiny file" may stay (their words, when a script had 110 KB; now 251 and 279).

## The rework

What has to go and is not certainly the author's moves to the folder for temporary files, with a note in the skill's folder; the critic's steps; `one-way-to-find`; `loose-ends`. The briefs hold all that is decided.

- **All of it is in**, `99791ea` (30 December, 21:26), by the agent `ad59e1c0c63ee9fc2` (the critic, Opus), `work/less-code/rework/brief.md`, `plan.md`, its `state.md`. Linux whole without a failure; Windows by scenarios. I have read what moves, replaces and deletes, the state, the versions, the wait and the clones in the sh script.
- **All mends are in, `2a84e85`; the long lines are broken, `3bb31de`**, proved by machine to be the same code. Read by me, accepted. Whole suite on Windows, in WSL and with macOS's bash 3.2: no failure. GitHub, run 52887575543: Ubuntu, macOS 15 and 26, Windows, about 1545 checks each, and the job `defender`: no failure; Codeberg answered.
- **The rehearsal with the real hosts** on a copy of the developer's skills, every command that asks nothing: 31 December, 07:27, on `3bb31de`, all as it should be. The dialogue walked through on Windows with made-up hosts: as it should be.
- **The wait and another main branch:** GitHub's `HEAD@{…}` is HEAD's own log and tells of the former main branch for the time before a switch (`docs/research.md`); GitLab's list goes by the name of the branch. So the state keeps the name of the main branch (`main`), and with another name the wait starts from now. The developer knows.
- **The reviewer** is through: `review-3.md` (31 December, 04:30). One serious find, brought by the mends, in both scripts: a clone that was broken off at one certain place never goes on (nothing is lost). It is not needed again unless something large changes.
- **The builder**, the agent `ad59e1c0c63ee9fc2`, is through and waits: remarks of the developer on the dialogue would go to it.
- **The chains** are through (the agent `aa74200665d69825e`, `work/less-code/rework/chains/findings.md`): on `2628a38` and later nothing of the person's is lost, no version comes before its time, nothing is left to mend; a sample ran on `3bb31de` too, in WSL and on Windows. Its findings 4 to 8 stay. `docs/testing.md` says which part to run after which change.
- Nobody works any more, and nothing of our runs is left on this computer but `D:\sr-sbml8_o9`.
- Left as it is: an edited copy of the latest version beside an unedited old one goes as a whole with `enable` and stays with `install`, for `enable` must not read a text that may have to wait; an unedited copy that a program has only through a link does not count.
- `D:\sr-sbml8_o9`, four empty folders left by a broken-off test: only a person may delete it (Claude Code's own safety check). The developer has been told and has the command.
- **Windows Defender** took README's command for people for a trojan when it was typed into the command prompt or started from Git Bash (`docs/research.md`). Since `b746a77` it is `powershell -NoProfile -Command "…"` everywhere, which passed from all of them. The developer knows.
- Decided by me on the tester's findings, README says so now: a copy is also held against the one that lies unedited in another program; by an address the latest version comes at once in the place of an edited copy too (the tester's finding 0: such a copy can only be told by the text of the latest version, and what waits must not be downloaded). After a break nobody says any more from which source the skill was before (`docs/folders.md`).
- Told the developer on 30 December, 19:25: the command that takes back is still given in one case, where the skill was kept up to date from another source, for then only its own files go and nothing of it lies in Temp (they were told that there would be none).

## After their yes to `main`

Merge, push, look at GitHub's run (the commands of README for `install` run against the real `main` there for the first time) and at its bar of languages (the two scripts only: `.gitattributes`), delete the branch, tell them the command from README.
What they still change in README goes into `README.md` and into `work/second-version/readme-draft-ru.md`, part by part. `dialogue-ru.md` is out of date and not needed any more: it goes with the folder.
Then close `second-version` and `less-code`: move what is lasting out, delete the folders, `local/npx-skills` and `%TEMP%\answers` with them. Next is `first-real-use`, on the developer's word.

**Owed:** rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.

**I have installed or scheduled nothing on the developer's computer.** What they turn on at the trial is theirs.
