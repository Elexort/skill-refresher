# State

**In progress:** `second-version`. Version 0.5.0 is in `main`; the repository has been public since 28 December 2026 by the
developer's word («Для прогонов можем сделать репозиторий публичным, но не релиз»): no release, no tag, no announcement.

**Version 0.6.0** (the dialogue, the command `install`, clones in "all") is on the branch `dialogue`, where this checkout stands. Two rounds were accepted at `37afb45`; since then the **third round** (`work/second-version/third-round/`: `brief.md`, `report.md`, the reviews; the developer's fifth to sixteenth answers at the end of
`work/second-version/menu/developer.md`). The developer tries 0.6.0 only when all of it is in and every chain of events has been tried. Everything decided is built (`6fe3301`).

- **The agent `ad201ed9a1552ecdf`** (the scripts): the last batch (43, 44, 46; `feb0b1b`) passed the whole suite on Windows and in WSL here and at GitHub on all four machines; the rule below is in too (`6fe3301`), GitHub's four machines are to pass on that commit, then it reports. **The scripts are frozen for the trial;** only a loss that needs no break opens them again.
- **The agent `aa74200665d69825e`** (the chains, by the developer's word «составить таблицу всех уникальных вариантов путей событий … не только данный кейс а все кейсы, если есть время»; brief `work/second-version/paths/brief.md`): since 11:20 on 30 December the final run on `feb0b1b`, Linux whole, Windows a sample, 360 random orders; then `config.md`, `table.md` and `findings.md` anew and its report.
- **The critic of the code has finished** (`work/less-code/critique/critique.md`; the developer: «критика запустить можно, но объединить вряд ли получится, два языка для нативной поддержки двух систем»). I promised to bring its conclusions after their trial: what they decide stands in `ROADMAP.md`, `less-code`. Two faults of the sh script that it found go in now, given to the first agent on 30 December at 11:50: `all_read` is never cleared, so after a failure of the host the second attempt takes no answer for a no; and `remove` without the lock finishes in the folders all the same. The PowerShell script stays as it is in `6fe3301`, so what is tried on Windows holds.
- **A gap in the chains:** they break the program at every place, but nowhere does a host fail at every single question, and just there the critic found a fault against the project's first rule. When the second agent has reported, it builds a step "silent at N" like "broken at N" and runs the most important chains with it, in Linux, once. The developer's trial does not wait for it, the merge into `main` does.
- `table.md` was held against README by a reader who had not seen the program: `second-look.md`, 16 groups; what is left of them is in `ROADMAP.md`.
- I ran the chains of 35 and 37 on 37f2bc6 in WSL at every place of the break: all in order. Windows is still to come.

**Waits for the developer's answer** (asked on 30 December, 12:23): «Берём с этими уточнениями и в таком порядке?» It is about their own idea (the end of `work/second-version/menu/developer.md`): what has to go and is not certainly the author's is moved to the folder for temporary files, and a loud note in the skill's folder
says where to. My four points on it: (1) on macOS and Linux `/var/tmp`, not the usual one (Linux: `/tmp` lives in memory on new systems and goes at a restart, at the latest after 10 days, `/var/tmp` 30 days; macOS: `$TMPDIR` 3 days without being opened, `/var/tmp` is to outlive a restart, to be checked on a real one; Windows: `%TEMP%` is hardly ever cleaned);
(2) always, when a file goes that is not exactly one of the author's, also an edited one that an ordinary update replaces; only what is in the way is moved, the rest of the person's stays; (3) the program deletes the note once the files are gone; (4) a folder under git with changes that are not pushed is still not replaced, but asked in a simple way.
What goes with it: putting an old folder back after a kill, holding an edited copy against all old versions (the price: an old copy with an edited SKILL.md, given an address, moves as a whole, with the login beside it), the rare cases of git. Estimate: some 200 of 3,400 lines in each script, some 350 with the critic's other steps.
Order I proposed: the trial of 0.6.0 as it is, for the questions and commands do not change; then one rework of all this with their remarks; the chains once more; only then `main`.

**Decided before:** their answer of 30 December, «Берём правило», a version counts as found if at least half of the files fit, those of less than 20 bytes not counted; at the end of the brief. It is built (`6fe3301`); only the chains that it concerns are run once more, by the second agent, on the commit
I name to it (its contents have to be longer than 20 bytes for that), and the whole suite at GitHub.

README says now, as promised on 30 December, that the program updates skills and not the programs they teach to use (`browser-use` is the case), and that a file of the person's own goes too where the version of a copy is not found (finding 48; left as it is, the developer was told).
GitHub's bar of languages shows the program alone (`.gitattributes`) only once `dialogue` is in `main`.

**The rehearsal on a copy of the developer's skills is done** (Windows, `6fe3301`, real hosts but for the last): the first screen, "Choose all", several at once, changing the wait, `install` asked and with programs named, `add ADDRESS` from another source and back (the same text again), turning off one and two in the dialogue, `status`, `uninstall`: all right.
The first `install` took 54 seconds while the tests ran beside it, the second 15: look once more on an idle computer.

**When the agent reports:** look at the edit of the shell's profile and at the change of source first, then README and the skill for agents; go through the dialogue and `install` on the copy of the developer's
skills; `ARCHITECTURE.md`, `docs/choice.md`, `ROADMAP.md` (the addition to `one-way-to-find` is built in part 2), `dialogue-ru.md` and the Russian README; tell the developer that "Choose all" now takes `read-page` too;
then the command for their trial, with what it changes on their computer: "Choose all" brings `browser-use` to the skill for a newer program than the one installed (so leave it out, or update the program), takes `read-page`
as a clone and leaves `unity-cli` out. Only then the question that is still open: **may 0.6.0 go into `main`?** I promised: «Пока вы его не посмотрите, пользователям 0.6 не отправлю». After their yes: merge, push, look at
GitHub's run (the commands of README for `install` run against the real `main` there for the first time), delete the branch, tell them the command from README.

**Facts for the name** (read in the installers themselves, 29 December): Claude Code, Codex and Cursor put their command into `~/.local/bin`, uv too, Claude Code and uv on Windows as well. The profile is
edited by uv, Bun, OpenCode and Codex; Claude Code and Cursor print the command to be typed. Codex's choice of the file: macOS zsh `~/.zprofile`, macOS bash `~/.bash_profile`, Linux zsh `~/.zshrc`,
Linux bash `~/.bashrc`, else `~/.profile`; its lines stand between two marks. Debian's `~/.profile` takes `~/.local/bin` in at login if the folder is there. Bun and Deno on Windows also change
`$env:Path` of the PowerShell they run in, which helps only where `irm | iex` is typed into PowerShell itself.

**Seen and left as it is:** after `browser-use` had been turned on, off and on again while GitLab refused, the program asked where to update it from. By the rule:
its newest version is of 9 December, and a repository on GitLab that is older than that gave no answer.

**README** they will read when the version in progress is finished: ask then whether its words about hacked skills ("With protection") are to be
softened too, as they wanted in the dialogue; and whether "One tiny file" may stay (their words, when a script had 110 KB; now 251 and 279 KB: "One file" is still true). The critic would shorten the paragraph "A copy counts as this skill if more than half …" to a line.

**To propose after the trial:** `seldom-on` in `ROADMAP.md`: count the wait from the host's own log, so that a computer that is on once a week gets its updates too. It changes a rule of `CLAUDE.md`, so it needs their word.

**Then:** move what is lasting out of `work/second-version`, delete the folder and the item, `local/npx-skills` and `%TEMP%\answers` with it. Next is `first-real-use`, on the
developer's word; they want to try the dialogue on the real program themselves.

**The rules' `inbox.md`** has what the trial of all chains gave (30 December); correct it if the last run shows anything else.

**Owed:** rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and
`local/test-in-wsl.sh`.

**Nothing is installed or scheduled on the developer's computer.**
