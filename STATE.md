# State

**In progress:** `second-version`. Version 0.5.0 is in `main`; the repository has been public since 28 December 2026 by the
developer's word («Для прогонов можем сделать репозиторий публичным, но не релиз»): no release, no tag, no announcement.

**Version 0.6.0, the new dialogue and the command `install`,** is ready on the branch `dialogue`, where this checkout stands. Both rounds are accepted; the
scripts and tests are those of `37afb45`. The whole suite without failures: Windows here 637 checks, WSL 609, GitHub's run 52395445431 on Linux, Windows
and the newest macOS. macOS 15 got no machine there in the first attempts; the scripts before the last five small changes (`d932dcf`) passed on it. To try again:
`gh run rerun 52395445431 -R Elexort/skill-refresher --failed`. I went through the dialogue on a copy of the developer's skills with the real hosts, also
while GitLab refused: `browser-use` finds its author by itself.

**Waiting for the developer's word: may 0.6.0 go into `main`?** Asked on 29 December, with the command that starts it from this checkout: they wanted to look
at the dialogue and at all commands and flags once more, and I promised: «Пока вы его не посмотрите, пользователям 0.6 не отправлю». After their yes:
merge, push, look at GitHub's run (the commands of README for `install` run against the real `main` there for the first time), delete the branch, tell them
the command from README.

**Seen and left as it is:** after `browser-use` had been turned on, off and on again while GitLab refused, the program asked where to update it from. By the rule:
its newest version is of 9 December, and a repository on GitLab that is older than that gave no answer.

**README** they will read when the version in progress is finished: ask then whether its words about hacked skills ("With protection") are to be
softened too, as they wanted in the dialogue.

**Then:** move what is lasting out of `work/second-version`, delete the folder and the item, `local/npx-skills` and `%TEMP%\answers` with it. Next is `first-real-use`, on the
developer's word; they want to try the dialogue on the real program themselves.

**Owed:** rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and
`local/test-in-wsl.sh`.

**Nothing is installed or scheduled on the developer's computer.**
