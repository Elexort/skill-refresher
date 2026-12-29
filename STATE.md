# State

**In progress:** `second-version`. Version 0.5.0 is in `main`; the repository has been public since 28 December 2026 by the
developer's word («Для прогонов можем сделать репозиторий публичным, но не релиз»): no release, no tag, no announcement.

**Version 0.6.0, the new dialogue and the command `install`,** is ready on the branch `dialogue`, where this checkout stands. Both rounds are accepted; the
scripts and tests are those of `37afb45`. The whole suite without failures: Windows here 637 checks, WSL 609, GitHub's run 52395445431 on all four machines.
I went through the dialogue on a copy of the developer's skills with the real hosts, also
while GitLab refused: `browser-use` finds its author by itself.

**The third round** (brief, `report.md`, `review.md` in `work/second-version/third-round/`; the developer's fifth to tenth answers at the end of `work/second-version/menu/developer.md`). The developer tries 0.6.0 only when all of it is in.
- Built, reviewed twice and pushed (`6b8694f`): the name works at once (accepted: «1 Принято»); "Choose all" asks nothing about skills whose source is not known (shown to them twice, no objection); `install` replaces without a question
  (their proposal) in ordinary folders. I have read the places that write into the user's own files, they are in order. GitHub's run of it, the first on macOS: 52485565841, started 29 December; a background command waits for it.
- Not built, waits for the answer below: the guess who develops a skill goes (part 3), folders under git, what becomes of the former folder. The agent `ad201ed9a1552ecdf` has stopped and goes on by a message.

**Waiting for the developer's answer;** the agent has been told not to build these until I write. Their tenth answer showed that skipping a folder under git is wrong: who has cloned a fake could not replace it, and it
would go on working. I took that proposal back and put this in its place:
- **`install` always replaces, and the former folder is not deleted but moved whole into the program's own folder** (`~/.skill-refresher/.replaced/`, no agent reads it there), with a line that says where it is and that it may
  be deleted. One rule for all folders, under git or not. It takes the place of both the exception for git and `SKILL.md.bak`. `uninstall` leaves what was moved there and says so.
  - Moved: another skill of the name, whoever it is from. Not moved but written over as by an update: a copy of the same source, an edited one too, and what this program put there from the source before.
  - A clone of the very repository in the address stays a clone and is turned on. A link: only the link goes, what it leads to is not touched, and it is said where it led.
  - A folder without a SKILL.md at its top is no skill (it may hold ten others, as Hermes has them): left alone and said, as now.
- "Choose all" has no special behaviour for git: it takes such a folder like any other skill, and git updates it from its own address.

What it rests on (29 December):
- In the issues of `npx skills`, which replaces without keeping anything, the losses were in ordinary folders, none under git: [604](https://github.com/vercel-labs/skills/issues/604) skills written by the person themself (`remove --all`),
  [1906](https://github.com/vercel-labs/skills/issues/1906) somebody's own version replaced by the published one, [455](https://github.com/vercel-labs/skills/issues/455) own files beside a skill lost at an update,
  [1723](https://github.com/vercel-labs/skills/issues/1723) ten skills in a folder `research` lost when a skill of that name was installed. So git is the wrong sign both ways.
- Claude Code itself keeps what it takes away in `~/.claude/skills/.trash`.
- Tried: a clone with an unpushed commit, an edit, a second branch and an ignored `.env` is whole after the move. On Windows a folder in which some program stands cannot be moved: nothing is changed then, and it must be said.
- Tried: today `install` over an ordinary copy of a fake leaves the fake's own script in the folder. With the move the new skill comes in clean.

**For the agent with the answer:**
- Its question on Windows's PATH: yes, an entry of ours that the person has taken out does not come back with the next `add`, as on macOS and Linux.
- Its question on `install --all` and "Choose all": if the former folder is moved away, then a copy of another skill in the own folder of a program that reads the shared one (`~/.codex/skills`) goes too, for a program that is named and for "all":
  a fake must not go on working there. The new skill then comes only into the shared folder, so nothing shows twice.
- `add-all` does not name a folder that is left alone because another skill of the same name lies there; `add`, `install`, `status` and the dialogue do (tried with two skills called `demo`).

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
