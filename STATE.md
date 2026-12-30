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
- **Mended by me since:** the sh of macOS could not read the script (`b8a2de8`; now a test looks for such places, and `local/bash-3.2` is that shell for WSL); the site's log does not count for days on which we have looked ourselves (the state's `looked`), or a branch that is made the main one would bring its version without any wait. The reviewer has not seen the second one: it belongs into the last look.
- **The reviewer**, the agent `a4e513f8093e1aab2` (Opus), has written `review-1.md` (the moving) and `review-2.md` (the rest). It has still to look at the mends, both batches in one go, `484f5a2` to the builder's next commit: this comes before the last run of everything.
  Part 1 is mended in `b746a77`; I have read in both scripts what moves and deletes there, and it is as it should be.
  Of part 2 the builder has 1 to 5 and 8. Not taken: 6 (a version withdrawn and published again between two checks goes in by the day it was first seen: asking the log anew when it falls due would start the wait again wherever the log gives no answer) and 7.
- **The builder**, the agent `ad59e1c0c63ee9fc2`, is at `review-2.md` since 22:55 (my message holds the decisions: a person's folder in the place of a clone's file moves away; the log is believed only if it tells of the moment of `looked` what we saw then; an empty `there` means the root and nothing else; two texts; the example in the help of the first question). It pushes once and reports. What the chains find comes to it after that, in one batch; (8), the long lines, as the very last commit.
- **The chains:** the agent `aa74200665d69825e`, `work/less-code/rework/chains/`: the whole table on `99791ea`, new starts on `b746a77`, 300 random orders, silence at every question; until the morning. Reports once. When the builder's second batch is in, I name the commit to it: the chains about clones, the wait and the moving run once more on it, and 100 random orders with new seeds.
- **At GitHub, `b746a77`** (run 52816809250): Windows 1380, Ubuntu 1371, macOS 26 1373 checks ok, the job `defender` too; the one that failed everywhere, "one of them goes: the other is it", is out of date since `484f5a2`, and the builder corrects it. macOS 15 had no machine this time (it passed on `cfcee70`). Codeberg did not answer once this night, so its part of `tests/real.py` was passed over: look at it in the last run.
- **Windows Defender** took README's command for people for a trojan when it was typed into the command prompt or started from Git Bash (`docs/research.md`). Since `b746a77` it is `powershell -NoProfile -Command "…"` everywhere, which passed from all of them. The developer knows.
- Decided by me on the tester's findings, README says so now: a copy is also held against the one that lies unedited in another program; by an address the latest version comes at once in the place of an edited copy too (the tester's finding 0: such a copy can only be told by the text of the latest version, and what waits must not be downloaded). After a break nobody says any more from which source the skill was before (`docs/folders.md`).
- **For the builder's third batch** (the chains' findings on the finished rework, `chains/findings.md`, its first part): 1, `install` moves an edited old copy as a whole although the same old version lies unedited in another program; README is right, `install` has to do as `add` does. Its 0 (a note that goes with `new`) and 3 are in the second batch already; its 2 stays, as I have written to the tester.
- Told the developer on 30 December, 19:25: the command that takes back is still given in one case, where the skill was kept up to date from another source, for then only its own files go and nothing of it lies in Temp (they were told that there would be none).
- Findings go to the builder in one batch each time. The long lines are broken in the very last commit. Then the whole suite here and at GitHub.
- The rehearsal with the real hosts on a copy of the developer's skills, every command that is not a dialogue: done on 30 December at 21:57 on what is now `484f5a2`, all as it should be; once more after the last mends. `ARCHITECTURE.md`, `docs/folders.md`, and the new `docs/dialogue.md` and `docs/program.md` are written for `99791ea`: hold them against the last mends.

## After their yes to `main`

Before they read them, bring `work/second-version/dialogue-ru.md` and `readme-draft-ru.md` in line: the second is that of 29 December, without moving, the site's log and what `add` does with an address. Merge, push, look at GitHub's run (the commands of README for `install` run against the real `main` there for the first time) and at its bar of languages (the two scripts only: `.gitattributes`), delete the branch, tell them the command from README.
Then close `second-version` and `less-code`: move what is lasting out, delete the folders, `local/npx-skills` and `%TEMP%\answers` with them. Next is `first-real-use`, on the developer's word.

**Owed:** rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.

**I have installed or scheduled nothing on the developer's computer.** What they turn on at the trial is theirs.
