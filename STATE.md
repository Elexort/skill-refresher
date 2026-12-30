# State

**In progress:** `second-version`. Version 0.5.0 is in `main`; the repository has been public since 28 December 2026 by the
developer's word («Для прогонов можем сделать репозиторий публичным, но не релиз»): no release, no tag, no announcement.

**Version 0.6.0** (the dialogue, the command `install`, clones in "all") is on the branch `dialogue`, where this checkout stands. Two rounds were accepted at `37afb45`; since then the **third round** (`work/second-version/third-round/`: `brief.md`, `report.md`, the reviews; the developer's fifth to sixteenth answers at the end of
`work/second-version/menu/developer.md`). The developer tries 0.6.0 only when all of it is in and every chain of events has been tried. Everything decided is built (`37f2bc6`).

- **The agent `ad201ed9a1552ecdf`** (the scripts): the last look of its reviewer at 37f2bc6; five small mends from `work/second-version/paths/second-look.md` (end of part 6 of the brief; the main one: `install --all` passes over an edited copy of this very skill in Codex' own folder); `menu/screens.md`; the whole suite on Windows, in WSL and on GitHub's four machines; the report with
  the commit. It knows where to stop: what happens without a break, or after one break and the next step, is mended if something is lost or half done; anything rarer goes to `loose-ends` in `ROADMAP.md`. At most four runs at a time, its reviewer's included.
- **The agent `aa74200665d69825e`** (the chains, by the developer's word «составить таблицу всех уникальных вариантов путей событий … не только данный кейс а все кейсы, если есть время»; brief `work/second-version/paths/brief.md`): done are `config.md` (254 chains, on 5b3762f), `table.md` (739, on 12a103c), `findings.md` (38 entries; 35 and 37 were serious, mended: I ran their chains on
  37f2bc6 in WSL at every place of the break, all in order; Windows is still to come). Now it repairs four faults of the tests themselves (a fork in the stand-in, what is said after a break, the day after a `remove` that was broken off) and adds `--random N` to `tests/paths.py`; at most two at a time. Then it waits for the finished commit: both parts once more on both systems, on
  Windows the sample as before; I name it.
- `table.md` was held against README by a reader who had not seen the program: `second-look.md`, 16 groups; two serious ones were the tests' own faults, the rest is with the first agent or in `ROADMAP.md`.

**Nothing waits for the developer's answer now.** Told to them on 30 December: a copy none of whose files fits any version gets the author's; sizes are asked for before a download; going back to a former source keeps the person's own files; findings 28, 31, 35 and 37.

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

**To propose after the trial:** `seldom-on` in `ROADMAP.md`: count the wait from the host's own log, so that a computer that is on once a week gets its updates too. It changes a rule of `CLAUDE.md`, so it needs their word.

**Then:** move what is lasting out of `work/second-version`, delete the folder and the item, `local/npx-skills` and `%TEMP%\answers` with it. Next is `first-real-use`, on the
developer's word; they want to try the dialogue on the real program themselves.

**The rules' `inbox.md`** has what the trial of all chains gave (30 December); correct it if the last run shows anything else.

**Owed:** rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and
`local/test-in-wsl.sh`.

**Nothing is installed or scheduled on the developer's computer.**
