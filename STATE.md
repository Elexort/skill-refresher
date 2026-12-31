# State

**In progress:** the items `second-version` and `less-code`. Version 0.5.0 is in `main`; the repository has been public since 28 December 2026 by the developer's word («Для прогонов можем сделать репозиторий публичным, но не релиз»): no release, no tag, no announcement.

**Version 0.7.0** (the developer's word of 31 December, about 16:30: the project is getting closer to 1.0) is on the branch `dialogue`, where this checkout stands: 0.6.0 (the dialogue, the command `install`, clones in "all", the rework), finished with `3bb31de` (31 December, 06:36), and what came of the developer's remarks since (below). 0.6.0 was never in `main`.

## With the developer

**README is through.** All their remarks of 31 December are in (`bf5c569`), they have read it again: «Остальное по ридми ок» (`work/second-version/menu/developer.md`, answers 25 and 26). GitHub, run 52941458706 on that commit: through on 31 December at 14:28, see its end there.

**They have begun to look at the dialogue** (31 December, about 14:10): they installed the program themselves from this checkout and turned `exa-search` on, with a wait of 1 day. It lay already in all four programs that were found (Universal, Claude Code, Antigravity, LM Studio), so nothing was added, and the program did not say so. This installation is theirs: do not change it.
When the change below is in, they look again and say whether 0.7.0 may go into `main`. The question, word for word: «Когда посмотрите: отправляем 0.7.0 в основную ветку или сначала что-то поправить?» I promised: «Пока вы его не посмотрите, пользователям 0.6 не отправлю».

**Decided by them on 31 December:** the dialogue does not install a skill from scratch: a person copies it once into the folder of any program, and the dialogue brings it into the others. `enable` without questions stays with the programs that have the skill. A row of the list of skills names the programs that have it, in brackets, and ends with one green word if its updates are enabled: `2) exa-search (Universal, Claude Code, Antigravity) ENABLED`. The question about programs is one, in look and in code, for the dialogue and for `install`.

**Agreed on 31 December, about 14:35** (the twenty-seventh answer): the one question about programs, as proposed, and more: `enable` and `disable` take the place of `add` and `remove`, the state is called enabled or disabled everywhere, a row ends with a green `ENABLED` (not `auto`), `installed` is blue where a copy is not updated. A program counts by its folder alone, for whether it is still installed cannot be told
for certain without code for each; every program that is updated is named (on the developer's: `browser-use` also in OpenClaw, OpenCode, GitHub Copilot and Cursor). No command may begin to ask that did not before.
**In work since 14:48** by the agent `ad59e1c0c63ee9fc2`, in this checkout: `work/second-version/programs/brief.md`, its `state.md` and `report.md` beside it; it starts the reviewer itself and commits, I push. The number is new too, or the developer's computer would go on with its copy of 0.6.0. README and its Russian text are mine and are changed already.
**The question was talked over once more and is agreed** (the twenty-eighth and the twenty-ninth answer, about 15:20): the same step in the same places, but its text says that updates are enabled wherever the skill is installed and in whatever is chosen; the programs that have it are named in the first line and are no rows; another skill of the name, or a copy changed by hand, is a row and is replaced when
chosen. One switch for a skill, none for a program. `ENABLED` stands once for a skill; what is not updated is called what it is, and the blue `installed` is gone. Section 4 of the brief is written anew, the agent has been told.
**Another skill of the name** (the thirtieth and the thirty-first answer, about 15:35): settled is that such a place counts as an empty one, with a note in its row of the question ("will replace another skill of this name"), that it is spoken of once in each mode and not at the end of the dialogue, and that nothing is replaced in the dialogue where its row was not chosen. It stands in the brief (sections 3 and 4), the agent has been told.
**Different skills under one name** (the thirty-second answer, about 15:55): settled is that the dialogue shows the source of each of the different copies and the person chooses, that what is not chosen counts as not installed there, and that `enable <name>` refuses such a conflict with the links. It stands in the brief, the agent has been told.
**What a link may replace** (the thirty-third answer, about 16:10): agreed. `enable` replaces nothing, with a link either; `install` replaces only in the programs named, with `--all` in all, also when the source changes. It stands in the brief ("What the commands do with an address"), the agent has been told, README and its Russian text are changed by it. 
**The end says outright what happened** (the thirty-fourth answer, about 16:15, "a rule for any case"): in the brief under that heading, with the ends where it does not hold; the agent has been told.
The rule stands in `CLAUDE.md`, by their word.
**The critic of completeness is through** (`work/release/completeness/report.md`, 31 December, 16:44). Checked by me: `main` is not protected and private reports are off; a service of systemd does not see the shell's proxy; `enable <skill> --safe-days 0` brings a waiting version at once; `status` does say that the site did not answer, but "up to date" when no check has begun for weeks;
`npx skills` 1.13.0 has the wait, off by default, and nothing that schedules; snap skips a version that was gone back from (its code, `Block`).
**Waiting for them** (16:50), the plan up to 1.0: 0.7.0 goes into `main` after their look; two weeks of real use on their computer; meanwhile 0.8.0 with: a way back to the version before (a command and a row in the menu; the bad version is not installed again, the next one is), protection of `main`, private reports, `SECURITY.md`, `status` tells of a waiting version of the program itself;
the proxy of the shell on macOS and Linux; README: the difference to `npx skills`, a picture of the interactive mode, a fix at once by `--safe-days 0`, "One file", for authors one line in place of the two files, macOS 15 and newer (13 and 14 should work). After 1.0: `install` with the address of a collection. Advised against: a signature, notices, private repositories. The questions, word for word:
1. «Возврат к прошлой версии делаем до 1.0? Советую да. Иначе хватит абзаца в README о том, как вернуть старое вручную.»
2. «Включить в настройках репозитория защиту основной ветки и закрытые сообщения об уязвимостях? Советую да, работать это не мешает.»
3. «Имя `skill-refresher` и адрес `Elexort/skill-refresher` окончательные? Авторы скиллов вставят команду с этим адресом к себе, и после 1.0 его уже не поменять. Советую оставить.»
And «Берём такой план?» Small things of the report that need no word go along with 0.8.0: "No skills were found" says that only the home folder is looked at; `status` remarks on a last check over a week ago; a form for reports; the notice of the MIT project that the list of folders came from; topics of the repository; what to do about a bad release, in `docs/program.md`.
**Owed:** `docs/research.md`, "Other tools": the wait of `npx skills` is out (the file is in the builder's hands until it commits).
**The changelog** holds only the points that make one want a version (their word, 16:40): rewritten, `788a138`, the builder knows.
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
