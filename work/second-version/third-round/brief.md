# Brief: the third round of 0.6.0: the name at once, "all" without needless questions, what `install` replaces

The developer has seen the finished 0.6.0 and answered: the fifth to the seventh answer at the end of `work/second-version/menu/developer.md`. They try
the version only when this is in. You built the first two rounds; the branch is `dialogue`, `VERSION` stays 0.6.0 (it is not in `main` yet).
Keep your state in `state.md` and your report in `report.md` in this folder; `menu/screens.md` stays the place of the screens.

Parts 1 to 4 are decided and can be built now, in this order. One thing in part 4 is open; I send the answer while you work.

## 1. The program is called by its name at once, wherever that can be had

One rule on all systems:

- **The terminal knows `~/.local/bin` already** (it is in PATH): the starter goes there, on Windows too. The name works at once, in windows that are open too.
- **It does not:** we make a folder known ourselves, and the name works in new windows. Windows: `.bin` in the user's PATH, as now. macOS and Linux:
  the link in `~/.local/bin`, as now, and a block in the shell's profile that puts this folder into PATH.

What has to hold:

- The full path that README and the skill for agents give stays right in every case. So on Windows `.bin` with its two starters is always made; only the entry in PATH is spared.
- A file of our name in `~/.local/bin` that is not ours is neither overwritten nor deleted: then it goes on as if the folder was not known, on macOS and Linux as today.
- On Windows the PATH that counts is the one in the registry, the user's and the machine's: a new window gets that. One that only this process has may come from a
  PowerShell profile, which cmd does not read. Mind variables in it, the case, a trailing backslash.
- On macOS and Linux it is the `$PATH` of this start. A program started from the desktop may have a shorter one than the terminal, so the block itself looks first
  whether the folder is in PATH, and does nothing then.
- The folder goes to the end of PATH, not to the front: an older copy of somebody else's tool in it must not begin to win over the one in use.
- Which file, by `$SHELL`: macOS zsh `${ZDOTDIR:-$HOME}/.zprofile`; Linux zsh `.zshrc` there; Linux bash `~/.bashrc`; macOS bash the first of `.bash_profile`, `.bash_login`, `.profile` that
  is there, else a new `.bash_profile` (made beside a `.profile` it would hide that one from bash); fish a file of our own, `conf.d/skill-refresher.fish` in its
  configuration folder; any other shell: nothing is edited, the full path is shown as today.
- The block stands between two marks, as Codex's installer does it (`# >>> Codex installer >>>`). The file may be a link into somebody's dotfiles, or read-only (Nix):
  write through the link, keep its mode; if it cannot be written, leave it. The last line may have no end of line.
- It is written only when the link is made for the first time, not at every `add`: whoever takes it out does not get it back.
- `uninstall` takes out exactly our block and leaves the rest byte for byte; a file that we made and that is empty then goes too; so do the starters in both places, if they are ours.
  `remove` and `remove-all` touch none of it.
- When the first skill has been turned on and this very window does not know the name, one line says so, in the dialogue and after `add`, `add-all`, `install`: "In a new terminal window
  this program is called by its name: skill-refresher". `how` goes on as it is: the name if this window knows it, else the full path.

Try it for real where the tests can: on macOS `zsh -lc 'command -v skill-refresher'`, on Linux `bash -ic`, on Windows through the registry's PATH. On this computer
nothing outside a made-up home and the tests' own registry key is touched: `~/.local/bin` is in the developer's real PATH.

## 2. "Choose all" does not ask about skills whose source is not known

For "Choose all" and for "turn on for all" of the long list:

- No question about one whose source was not found, or for which there are only similar ones. One line names them before the closing line, for instance: "It was not found where these come
  from, so they were left out: my-notes, unity-cli. To turn one on, choose it by its number." Those that cannot be kept up to date for another reason (installed from an ordinary
  website, gone from the repository) are said as `add-all` says it, without a question too.
- Still asked at the end: those that somebody has proved to have published while the author is not certain.
- Whoever has typed the numbers is asked as now.
- Before one is called not found, it is looked for once more in the repositories that were read after it: today it depends on the order (`tests/demo.py --first`,
  "Choose all": `frontend-design` lies in the repository of `pdf`). It costs no request. In `add-all` too, and for typed numbers before the question.

## 3. The program does not guess any more who develops a skill

`own_work` / `Test-OwnWork` goes, with its texts ("You work on it yourself", "left out, you work on it yourself"), in the dialogue, `add-all`, README, the skill for agents. A clone is taken like any other skill. git keeps what
is the person's: I tried an unpushed commit, an edit, a branch of their own (each time git refuses and `status` says so) and a new file (it stays, the update goes in);
put these four into the suite. A link into a checkout is left alone as now: there we would write into somebody's repository past git.

## 4. `install`: the address is the truth, it replaces without a question or a refusal

The developer's words: «Предлагаю заменять без каких либо вопросов. Указана конкретная ссылка значит это источник истины». In a terminal or not, with programs named or chosen from the list:

- **The skill is on from another source:** the source changes. The new one's latest version goes into every folder that is kept for this skill and into the programs named; what the old version's list has
  unchanged and the new one does not have is deleted, as at an update. The days set before stay unless others are given. The closing line names the programs, and a line says from where
  it was updated until now. If the new source cannot be read or downloaded, or on a Ctrl+C before that, everything stays as it was, the old source on.
- **Another skill of the name, or a copy changed by hand,** in the folder of a program named: replaced. Folders that are not named and not kept by us are left alone and said, as now.
- **On from the same source:** as now, and a changed copy in a program named is brought to the installed version.
- **Not touched, and said:** a folder that is a git repository itself, and a link into a checkout. If it could be put nowhere, the exit code is 1.
- The question "where to install" stays, for whoever names no program at a terminal. The one after it, "Replace it with the published one?", goes, and so do the texts "a skill can have only one source …
  turn that off first" and "To be asked whether to replace what is there …".
- **`add ADDRESS`** stays as it is: it turns on what is there, and refuses if that was never published there. Its refusal ends with the command that puts the other one in its place: `install ADDRESS` with the
  programs that have the copy.
- **The dialogue** stays as it is: an address pasted for a skill that is there, and the copy is not from it: it asks.

**Open, the answer comes:** whether a file that is replaced here and can be got nowhere else is kept beside as `SKILL.md.bak`, with a line that says so. "Nowhere else": it is not of the version that this program
installed, nor is it any version of the new source. Build the rest so that this can be added in one place.

## Tricky places

- Part 4 changes the source of a skill that is on: a run by the scheduler may be going on at that moment (the lock), and what was cut short must be finished from the new source, not from the old one.
- Part 1 edits a file of the user's. A mistake there breaks their terminal: have the reviewer look at exactly this, and try the block in every shell that can be had.
- Both scripts are twins; `tests/names.py` watches names in both.
- The rule that is new in `CLAUDE.md`: no narrow sign by which the program decides something by itself without the developer's word. If you need one, ask.

## Checks and documents

- While you work, only the scenarios concerned. The whole suite here, in WSL and on GitHub once, when all is in; a macOS 15 job without a machine: `gh run rerun <run> --failed`.
- A reviewer of its own (Opus) for parts 1 and 4, as in the earlier rounds.
- Yours: README, the skill for agents, `CHANGELOG.md`, `docs/testing.md`, `design.md` where it says otherwise now. Mine: `ARCHITECTURE.md`, `docs/choice.md`, `ROADMAP.md`, `STATE.md`,
  `CLAUDE.md`, the Russian texts: give me lines for them in the report.
- Commit by name, push `dialogue`, nothing into `main`.
