# State

**In progress:** the items `second-version` and `less-code`. Version 0.5.0 is in `main`; the repository has been public since 28 December 2026 by the developer's word («Для прогонов можем сделать репозиторий публичным, но не релиз»): no release, no tag, no announcement.

**Version 0.7.0** is finished on the branch `dialogue`, where this checkout stands; 0.6.0 was never in `main`. It has one question about programs for the dialogue and for `install`, the commands `enable` and `disable`, the source question for different skills under one name, and an end that says outright what has changed. How it was agreed and built:
`work/second-version/programs/brief.md` and `report.md` (all the new screens word for word are there), the developer's words: `work/second-version/menu/developer.md`, answers 26 to 36.

**Where it stands** (31 December, 23:30): built, reviewed and accepted. On `46020e0` the whole suites passed here (Windows 1853 checks, WSL 1862, with macOS's bash 3.2 1862), but GitHub's macOS 15 failed: two lines of the sh script had a comparison in `print` without brackets, which the awk of macOS refuses, so no question showed its rows there and
`enable <name>` found nothing. I had not run the suite with that awk, as `docs/testing.md` says. Corrected in `003309d`, with a check in `tests/names.py` that finds such lines at once; `local/original-awk` is there for the next time. Under way on `003309d`: the whole suite in WSL with macOS's shell and awk (`suite/mac-like.log` in the scratchpad), GitHub's run 53024408391. Their result is owed to the developer.

## With the developer

**They have tried 0.7.0: «В остальном пока что интерактивный режим ок»** (the forty-first answer). They have not said yet that it goes into `main`; I promised: «Пока вы его не посмотрите, пользователям 0.6 не отправлю».

**Waiting for their answer** (asked 31 December, about 23:30). Three proposals and one question:
1. The next question takes the place of the last one, results stay, foreign text is not touched. Tried on a copy: `work/ready-for-strangers/in-place/notes.md`.
2. "Nowhere else": not shown where the updates are enabled already, there it does the same as "back"; elsewhere it is called "Nowhere else, just enable updates".
3. `find_sources` is not split for its own sake, only when that place has to be changed anyway. That takes my earlier proposal back.

The question, word for word: «Отправляю 0.7.0 в основную ветку, как только прогоны пройдут, а замену текста и `Nowhere else` делаю первыми в 0.8.0?»

**What they were told with the new screens:**
- What has changed in README since they read it: the commands `enable` and `disable`; the interactive mode shows in which programs each skill is and puts it into more; a copy put somewhere by hand is found at the next daily check; it goes by folders alone; a skill that is put into another program gets its current version at once everywhere; `enable` with an address replaces nothing, and is needed if there are different skills
  under one name; the section "What happens to what is there already"; the source changes only in the programs named; the wording on macOS; a program that reads the shared folder has the skill of the name replaced there too.
- Decided by me: a copy that nobody named does not wait either when `install` changes the source and the new one once had it (README says so already).
- Debt: `ARCHITECTURE.md` has 196 lines and should have 150; not told to them yet. The long function that finds the sources of all copies: see the third proposal above.
- Not to choose `browser-use` before its program is updated (0.13.10 is installed, the skill of December is for 1.0; `browser-use --update`); "Choose all" takes it, and `read-page` too, their own clone, which git updates two days after a new version; `unity-cli` is not found, as it should be; `pdf` of `anthropics/skills` as a skill to install; `uninstall` takes it all back.
  If they disable and enable `browser-use` while GitLab refuses, the program may ask where to update it from. That is by the rule: its newest version is of 9 December, and a repository on GitLab that is older gave no answer.
- The command: `powershell -ExecutionPolicy Bypass -File` with the full path of `skill-refresher.ps1` in this checkout, in a `powershell` block of its own. They have been shown the new screens and told all of the above (31 December, 22:36), and started 0.7.0 themselves at 23:06: it has taken the place of the 0.6.0 that they had installed from here (`exa-search`, a wait of 1 day). That installation is theirs: do not change it.

**The name stays as it is for now** (the thirty-ninth answer). It is not asked again before the item `release`; what is known of names is there.

**`D:\sr-sbml8_o9`**, four empty folders left by a broken-off test: only a person may delete it (Claude Code's own safety check). The developer has been told twice and has the command.

## Who can go on

Mends of the scripts: the agent `ad59e1c0c63ee9fc2` (the builder, Opus; its reviewer is `a56ed58d5074488b0`). Both are through and wait.

## After their yes to `main`

Merge, push, look at GitHub's run (the commands of README for `install` run against the real `main` there for the first time) and at its bar of languages (the two scripts only: `.gitattributes`), delete the branch, tell them the command from README.
What they still change in README goes into `README.md` and into `work/second-version/readme-draft-ru.md`, part by part. `dialogue-ru.md` is out of date and not needed any more: it goes with the folder.
Then close `second-version` and `less-code`: move what is lasting out, delete the folders, `local/npx-skills` and `%TEMP%\answers` with them. Next is `first-real-use`, on the developer's word, and meanwhile `ready-for-strangers` (0.8.0).

**Owed:** rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.

## Left as it is, and known

- An edited copy of the latest version beside an unedited old one goes as a whole with `enable` and stays with `install`, for `enable` must not read a text that may have to wait; an unedited copy that a program has only through a link does not count.
- `install <address>` without programs, for a skill that its author has deleted: lists the programs first and refuses only afterwards.
- The findings 4 to 8 of the chains (`work/less-code/rework/chains/findings.md`).
- The command that takes back is given only where the skill was updated from another source before: then only its own files go, and nothing of it lies in the folder for temporary files.

**I have installed or scheduled nothing on the developer's computer.** What they enable at the trial is theirs.
