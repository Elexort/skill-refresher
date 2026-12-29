# State

**In progress:** `second-version`. Version 0.5.0 is in `main`; the repository has been public since 28 December 2026 by the
developer's word («Для прогонов можем сделать репозиторий публичным, но не релиз»): no release, no tag, no announcement.

**Version 0.6.0, the new dialogue and the command `install`,** is ready on the branch `dialogue`, where this checkout stands. Both rounds are accepted; the
scripts and tests are those of `37afb45`. The whole suite without failures: Windows here 637 checks, WSL 609, GitHub's run 52395445431 on all four machines.
I went through the dialogue on a copy of the developer's skills with the real hosts, also
while GitLab refused: `browser-use` finds its author by itself.

**The third round** (`work/second-version/third-round/`: `brief.md`, `report.md`, `review.md`; the developer's fifth to eleventh answers at the end of `work/second-version/menu/developer.md`). The developer tries 0.6.0 only when all of it is in.
- Built, reviewed twice and pushed (`6b8694f`), read by me where it writes into the user's own files: the name works at once; "Choose all" asks nothing about skills whose source is not known; `install` replaces without a question in
  ordinary folders. GitHub's run of it (52485565841): no failures on Windows, macOS 15 and Ubuntu, the real hosts and schedulers included, and a new window of zsh on macOS knows the name; macos-latest got no machine and was not tried.
- With the agent `ad201ed9a1552ecdf` since the eleventh answer: parts 3 to 5 of the brief. The developer's rule: a folder under git is neither updated nor replaced while something in it is not pushed, otherwise it is like any other; nothing is
  put aside, no `.bak`; other skills of the name are replaced. What I made of it and told them: new files that git does not know do not count and stay; an ordinary folder is replaced whole; of a link only the link goes.

**Waiting for the developer's answer:** «Оставляем `add` проверку, что ссылка подходит к скиллу, который уже стоит?» `add` with an address refuses if none of the copies is from there, and gives the `install` command. I advise to keep it: with
`add` nobody has asked for another skill, and an address that does not fit is most often a wrong one, found by an agent. The other way (their words «где откажет одна команда там откажет и другая» can be read so): `add` replaces as `install` does. Then
tell the agent.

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
