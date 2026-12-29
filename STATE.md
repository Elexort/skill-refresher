# State

**In progress:** `second-version`. Version 0.5.0 is in `main`; the repository has been public since 28 December 2026 by the
developer's word («Для прогонов можем сделать репозиторий публичным, но не релиз»): no release, no tag, no announcement.

**Version 0.6.0, the new dialogue and the command `install`,** is ready on the branch `dialogue`, where this checkout stands. Both rounds are accepted; the
scripts and tests are those of `37afb45`. The whole suite without failures: Windows here 637 checks, WSL 609, GitHub's run 52395445431 on all four machines.
I went through the dialogue on a copy of the developer's skills with the real hosts, also
while GitLab refused: `browser-use` finds its author by itself.

**The third round is with the same agent since 29 December;** the developer tries 0.6.0 only when it is in (their fifth to seventh answers, end of `work/second-version/menu/developer.md`). Brief:
`work/second-version/third-round/brief.md`. Its parts: 1, the name works at once (accepted: «1 Принято»); 2, "Choose all" asks nothing about skills whose source is not known (shown to them twice, no objection); 3, the
program does not guess who develops a skill (they doubted it, I agreed: git keeps a person's work by itself); 4, `install` replaces without a question (their proposal, I agreed).

**Waiting for the developer's answer** (their eighth answer: they want the options weighed); the agent has been told not to build these three until I write. My advice, put to them on 29 December:
The one rule for 1 and 2 that I propose: a folder with git in it is changed only by git and only from its own repository.
1. *"Choose all" and git clones* (part 3 of the brief): take them all, and one line on the next screen names them: git updates it and keeps your own changes; to leave it out go back and choose by number. The other
   options: leave out every folder with `.git` (exact, but as many instructions tell people to install by `git clone` as by `npx skills`, and those would have to pick each by its number); the guess as now.
   Against taking them: a clone kept on purpose at an old version, or on a branch without commits, is moved to the newest (tried). Tried on a copy of `read-page` with the real host: it is taken, and there is
   nothing to do in it, because whatever is pushed from the clone is in it already.
2. *`install` over a folder that is a git repository itself* (part 4). A clone of the very repository in the address is no conflict: it is turned on and git updates it (tried). One of another repository: leave it alone and say
   what is in the way: move or delete it and repeat the command. Today's refusal does not say that git is the reason: it needs a text of its own, with the repository's name. The others: replace the files and leave
   `.git` (edits are lost, git takes all files for changed and refuses to update, tried); delete the folder (unpushed commits are lost); delete it only if git says that all is pushed (a working folder is gone
   without a question, and more code for a rare case); put it aside into a folder of ours (they pile up; beside the skill it would show as a second skill).
3. *`SKILL.md.bak`* (part 4): where `install` puts a skill in the place of quite another one of the same name, the file it replaces is kept beside, with a line that says so. An edited copy of the same skill is overwritten
   without that, as an update does it.

**When the agent reports:** look at the edit of the shell's profile and at the change of source first, then README and the skill for agents; go through the dialogue and `install` on the copy of the developer's
skills; `ARCHITECTURE.md`, `docs/choice.md`, `ROADMAP.md` (the addition to `one-way-to-find` is built in part 2), `dialogue-ru.md` and the Russian README; tell the developer that "Choose all" now takes `read-page` too;
then the command for their trial. Only then the question that is still open: **may 0.6.0 go into `main`?** I promised: «Пока вы его не посмотрите, пользователям 0.6 не отправлю». After their yes: merge, push, look at
GitHub's run (the commands of README for `install` run against the real `main` there for the first time), delete the branch, tell them the command from README.

**Facts for the name** (read in the installers themselves, 29 December): Claude Code, Codex and Cursor put their command into `~/.local/bin`, uv too, Claude Code and uv on Windows as well. The profile is
edited by uv, Bun, OpenCode and Codex; Claude Code and Cursor print the command to be typed. Codex's choice of the file: macOS zsh `~/.zprofile`, macOS bash `~/.bash_profile`, Linux zsh `~/.zshrc`,
Linux bash `~/.bashrc`, else `~/.profile`; its lines stand between two marks. Debian's `~/.profile` takes `~/.local/bin` in at login if the folder is there. Bun and Deno on Windows also change
`$env:Path` of the PowerShell they run in, which helps only where `irm | iex` is typed into PowerShell itself.

**Seen and left as it is:** after `browser-use` had been turned on, off and on again while GitLab refused, the program asked where to update it from. By the rule:
its newest version is of 9 December, and a repository on GitLab that is older than that gave no answer.

**README** they will read when the version in progress is finished: ask then whether its words about hacked skills ("With protection") are to be
softened too, as they wanted in the dialogue.

**Then:** move what is lasting out of `work/second-version`, delete the folder and the item, `local/npx-skills` and `%TEMP%\answers` with it. Next is `first-real-use`, on the
developer's word; they want to try the dialogue on the real program themselves.

**Owed:** rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and
`local/test-in-wsl.sh`.

**Nothing is installed or scheduled on the developer's computer.**
