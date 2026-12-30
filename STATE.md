# State

**In progress:** the items `second-version` and `less-code`. Version 0.5.0 is in `main`; the repository has been public since 28 December 2026 by the developer's word («Для прогонов можем сделать репозиторий публичным, но не релиз»): no release, no tag, no announcement.

**Version 0.6.0** (the dialogue, the command `install`, clones in "all") is built and accepted on the branch `dialogue`, where this checkout stands: `work/second-version/third-round/report.md`. **Its scripts are closed at `7d1ce09` until the developer has tried it.** GitHub passed on all four machines (run 52717650938). Every chain of events has been run (`work/second-version/paths/`: `table.md`,
`config.md`, `findings.md`), but not on the last two commits, which are small. What is open: `work/loose-ends/list.md`.

## With the developer

**They try 0.6.0** (the command was sent on 30 December, 13:25 and again 13:58). Told with it: not to choose `browser-use` before its program is updated (0.13.10 is installed, the skill of December is for 1.0; `browser-use --update`); "Choose all" takes it, and `read-page` too, their own clone, which git updates two days after a new version; `unity-cli` is not found, as it should be; `pdf` as a skill to
install; `status`, `--help`, `uninstall`; at "GitHub did not answer" the command once more. Their remarks go into the last section of `work/less-code/rework/brief.md`.
If they turn `browser-use` off and on while GitLab refuses, the program may ask where to update it from. That is by the rule: its newest version is of 9 December, and a repository on GitLab that is older gave no answer.

**The four changes of the plan are decided** (30 December, 15:30: «Остальное ок», and for another disk: copy, compare, delete, instead of refusing; `developer.md`, the twenty-second answer). They are in the brief of the rework.

**Waits for their answer** (asked on 30 December, 15:40): «Начинать переделку сейчас, не дожидаясь вашей пробы?» They had said «Берём, после пробы»; by 15:34 the program was not on their computer yet. I recommend to begin: in a worktree of its own on a branch from `dialogue`, so that the command for the trial stays as it is; their remarks go in as they come. On their yes: start the agent named below; on a no: wait for the trial.

**To ask later:**
- After the trial: `seldom-on` of `ROADMAP.md`, count the wait from the host's own log, so that a computer that is on once a week gets its updates too. It changes a rule of `CLAUDE.md`, so it needs their word.
- When they read README, at the end: whether its words about hacked skills ("With protection") are to be softened too, as they wanted in the dialogue; whether "One tiny file" may stay (their words, when a script had 110 KB; now 251 and 279).
- **May 0.6.0 go into `main`?** Only after the rework, the chains and their look at it. I promised: «Пока вы его не посмотрите, пользователям 0.6 не отправлю».

## The rework

Decided by the developer on 30 December («Берём, после пробы»; their idea and my four points at the end of `work/second-version/menu/developer.md` and in `ROADMAP.md`, `less-code`). Order: their trial of 0.6.0 as it is; one rework of this, the critic's steps and their remarks; the chains once more, with a host that is silent at every question; only then `main`.

- `work/less-code/rework/brief.md`, with my answers to the plan at its end; `plan.md` there is accepted. The agent `ad59e1c0c63ee9fc2` (the critic, Opus) builds it, when the developer says so. Its reviewer: `a4e513f8093e1aab2`.
- `work/less-code/rework/chains/brief.md`, the agent `aa74200665d69825e`. **Part 2, a host that is silent at one question, is being done since 13:57**, on today's scripts, at most 2 runs at once while the developer tries the program; then part 1 (the checks follow the new promises), told to it at 15:40. Part 3 waits for a commit of the rework.

## After their yes to `main`

Before they read them, bring `work/second-version/dialogue-ru.md` and `readme-draft-ru.md` in line. Merge, push, look at GitHub's run (the commands of README for `install` run against the real `main` there for the first time) and at its bar of languages (the two scripts only: `.gitattributes`), delete the branch, tell them the command from README.
Then close `second-version` and `less-code`: move what is lasting out, delete the folders, `local/npx-skills` and `%TEMP%\answers` with them. Next is `first-real-use`, on the developer's word.

**Owed:** rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.

**I have installed or scheduled nothing on the developer's computer.** What they turn on at the trial is theirs.
