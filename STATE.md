# State

**In progress:** `second-version`. Version 0.5.0 is in `main`; the repository has been public since 28 December 2026 by the
developer's word («Для прогонов можем сделать репозиторий публичным, но не релиз»): no release, no tag, no announcement.

**Version 0.6.0, the new dialogue and the command `install`,** is ready on the branch `dialogue`, where this checkout stands. Both rounds are accepted; the
scripts and tests are those of `37afb45`. The whole suite without failures: Windows here 637 checks, WSL 609, GitHub's run 52395445431 on all four machines.
I went through the dialogue on a copy of the developer's skills with the real hosts, also
while GitLab refused: `browser-use` finds its author by itself.

**The third round** (`work/second-version/third-round/`: `brief.md`, `report.md`, `review.md`; the developer's fifth to sixteenth answers at the end of `work/second-version/menu/developer.md`). The developer tries 0.6.0 only when all of it is in.
- Built, reviewed twice and pushed (`6b8694f`), read by me where it writes into the user's own files: the name works at once; "Choose all" asks nothing about skills whose source is not known; `install` replaces without a question in
  ordinary folders. GitHub's run of it (52485565841): no failures on Windows, macOS 15 and Ubuntu, the real hosts and schedulers included, and a new window of zsh on macOS knows the name; macos-latest got no machine and was not tried.
- With the agent `ad201ed9a1552ecdf`: parts 3 to 5 of the brief, by the developer's eleventh and twelfth answer. A folder under git is neither updated nor replaced while something in it is not pushed (new files and those in `.gitignore` do not count and
  stay), otherwise it is like any other; nothing is put aside, no `.bak`; an ordinary folder with another skill is replaced whole; an address is the truth for `install`, for `add` and in the dialogue, and the answer says from where the skill was before and how to take it back;
  with an address a link is replaced by a copy.

- Decided last (thirteenth answer): in a folder under git where the person has edited a shipped file an update brings the other files and leaves theirs; it is refused only where git refuses. Built.

**Every chain of events, tried,** by the developer's word («составить таблицу всех уникальных вариантов путей событий … не только данный кейс а все кейсы, если есть время»): the agent `aa74200665d69825e`, which has not written the program, brief `work/second-version/paths/brief.md`.
- The first table, the edited shipped file, is done: `config.md`, 254 chains on 5b3762f, both systems alike, `findings.md`. I tried 1, 5, 6 and 7 myself: they hold. What follows from it is decided in part 6 of the brief of the third round and sent to the first agent.
- The first agent has built part 6 but for the asked point (351294e, `report.md`, `review-4.md`; WSL whole green, Windows only the scenarios concerned, macOS not yet). I tried it: right, but `add ADDRESS` over an edited copy of an old version lost the key beside it. That and `review-4.md` 3 (only the source's main branch counts as the
  author's) are with it now; the final whole suite on all systems and `menu/screens.md` come after the developer's answer.
- It goes on with all the other cases (`table.md`) on 7f26d6c; at the end everything runs once more on the finished commit. 0.6.0 goes to the developer for their trial only when both are through.

**The rule for an ordinary folder is decided** (their fourteenth answer): an edit stays until the author changes that very file, a file of the person's own always stays, the rest is updated. The table is at the end of part 6 of the brief of the third round, with what I found about big files: on Windows the checksum of 50 MB takes 10 s and 2.3 GB of
memory, and a version with a Git LFS file is refused as a whole. Sent to the first agent.

The mechanism is approved («Да, ок»): three checksums, what was installed, what lies there, what the author has now; the first time the installed version is looked up in the history, and a file that differs is asked about by itself. An empty file or one of zero bytes where the author's is not such counts as missing. The first agent builds
it, then come the reviewer, the documents and the final whole suite on all systems.

**Nothing waits for the developer's answer now.**

**30 December:** the rule is built and with its reviewer (a6d346c, 6983f46). I decided the agent's two questions and findings 23 to 34 (end of part 6 of the brief); to be told to the developer with the trial: a copy none of whose files fits any version gets the author's files; going back to a former source keeps the person's own files.
From now on only losses, half done folders and broken promises are mended before the trial, the rest goes to `ROADMAP.md`.

Both agents broke off on 29 December, about 22:00, because the subscription could not be used, and were told to go on at 22:35.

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

**Owed:** when the chains of events have been tried, add to the entry of 2026-12-29 in the rules' `inbox.md` what it gave: how many chains, what was found that the review had missed, what it cost.

**Owed:** rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and
`local/test-in-wsl.sh`.

**Nothing is installed or scheduled on the developer's computer.**
