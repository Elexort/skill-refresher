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

- **The builder** is the agent `ad59e1c0c63ee9fc2` (the critic, Opus): `work/less-code/rework/brief.md`, `plan.md`, its own `state.md`. **The moving is in: `64a584d`** (30 December, 19:15; the whole suite in WSL and the scenarios of this step on Windows without a failure; README held against the developer's decisions by me). It goes on with git (5), (6), (7), the wait by the log, `loose-ends`: written for both scripts, one commit
  each as soon as it passes. Then it reports.
- **The reviewer**, the agent `a4e513f8093e1aab2` (Opus), looks at `7d1ce09..64a584d` without clones since 19:20: `work/less-code/rework/review-1.md`. The rest at the end.
- **The chains:** the agent `aa74200665d69825e`, `work/less-code/rework/chains/` (`brief.md`, `findings.md`, `state.md`). Parts 1 and 2 are done: a host silent at each of 1,040 questions, and refusing at each, changed nothing for the worse on `7d1ce09`. Since 19:20: 300 random orders on `64a584d`, and a host that falls silent and stays so. When the wait by the log is in: `BY_LOG = True`.
- Told the developer on 30 December, 19:25: the command that takes back is still given in one case, where the skill was kept up to date from another source, for then only its own files go and nothing of it lies in Temp (they were told that there would be none).
- Findings go to the builder in one batch each time. The long lines are broken in the very last commit. Then the whole suite here and at GitHub.
- Then I do myself: a rehearsal with the real hosts on a copy of the developer's skills, every command that is not a dialogue; the item `antivirus` on one of GitHub's Windows machines with Defender switched on, which needs nobody; `ARCHITECTURE.md` and `docs/folders.md` rewritten to what is true then.

## After their yes to `main`

Before they read them, bring `work/second-version/dialogue-ru.md` and `readme-draft-ru.md` in line. Merge, push, look at GitHub's run (the commands of README for `install` run against the real `main` there for the first time) and at its bar of languages (the two scripts only: `.gitattributes`), delete the branch, tell them the command from README.
Then close `second-version` and `less-code`: move what is lasting out, delete the folders, `local/npx-skills` and `%TEMP%\answers` with them. Next is `first-real-use`, on the developer's word.

**Owed:** rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.

**I have installed or scheduled nothing on the developer's computer.** What they turn on at the trial is theirs.
