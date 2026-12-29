# State

**In progress:** `second-version`. Version 0.5.0 is in `main`; the repository has been public since 28 December 2026 by the
developer's word («Для прогонов можем сделать репозиторий публичным, но не релиз»): no release, no tag, no announcement.

**Version 0.6.0, the new dialogue and the command `install`,** is ready on the branch `dialogue`, where this checkout stands. Both rounds are accepted; the
scripts and tests are those of `37afb45`. The whole suite without failures: Windows here 637 checks, WSL 609, GitHub's run 52395445431 on all four machines.
I went through the dialogue on a copy of the developer's skills with the real hosts, also
while GitLab refused: `browser-use` finds its author by itself.

**Under discussion since 29 December; until it is settled the developer does not try 0.6.0** (their fifth and sixth answers, end of `work/second-version/menu/developer.md`).
Proposed to them, waiting for their yes to all of it:
1. *The name works at once*, by one rule on all systems (they are inclined to accept it). If the terminal knows `~/.local/bin` (it is in PATH), the starter goes there, on Windows too: the name works
   at once, in open windows as well. If not, we make a folder known ourselves, and the name works in new windows: Windows as now (`.bin` and PATH), macOS and Linux `~/.local/bin` and a line
   in the shell's profile, which `uninstall` takes out. This changes what `design.md` says ("no shell profile is edited"). Homebrew's folder, proposed before, is dropped: one more branch for the sake of
   windows that are open already. Not `%LOCALAPPDATA%\Microsoft\WindowsApps`: Windows's own folder of aliases, and not needed.
2. *"Choose all" asks nothing about skills whose source was not found or is only similar*: one line names them and says that each can be chosen by its number. It goes on asking where
   several have published this very version. Whoever has typed the numbers is asked as now.
3. *Does the person develop this skill here?* By the clone's own journal (`git log -g --format=%gs HEAD` has a line that begins with "commit"), not by the e-mail of the git settings, which may have changed
   since. `read-page`: 59 such entries; 70 of its 93 commits have the address of the settings, a noreply one. The journal is kept some 90 days; an older clone is then taken by "all", and
   git refuses by itself where there is work of the person's own.
4. *`install` from another repository than the skill is updated from*: today a refusal, `remove`, a second refusal ("another skill of the same name"), and only then a question at a terminal (tried on
   29 December). Proposed: at a terminal one question at once, "kept up to date from A; take it from B instead? The copies in all programs are replaced". Without a terminal, or with
   programs named, it refuses and says that only a person can replace it at a terminal: else a stranger's instruction could swap a skill with one command.

**A rule by the developer's word** («списки под конкретные скиллы не заводим 100%, даже какие то узкие механизмы … согласовывать со мной»); the wording was shown to them, into `CLAUDE.md` with their answer: «Никаких
списков и правил под отдельные скиллы. Любой узкий признак, по которому программа сама что-то решает о скилле или о компьютере, сначала согласуется с разработчиком». The other signs of
this kind were listed for them: a link into a git repository, more than half of the lines the same, a skill moved within its repository, a program is here if its folder holds something besides skills.

Told them besides: no rule for a skill that its own tool renews (nothing in such a folder tells it; what another tool has put there stays until the author's next version has waited, tried on 29 December).

After their yes: a brief, an agent (Opus), the suite on all systems, the text of the dialogue and README, then their trial. Only then the question that is still open: **may 0.6.0 go into
`main`?** I promised: «Пока вы его не посмотрите, пользователям 0.6 не отправлю». Then: merge, push, look at GitHub's run (the commands of README for `install` run against the real `main` there for the
first time), delete the branch, tell them the command from README.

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
