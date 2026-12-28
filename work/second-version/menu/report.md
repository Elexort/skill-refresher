# Report on 0.6.0: the new dialogue, `install`, clones in "all", `--help`

Branch `dialogue`. Everything in the brief and the later messages of the lead is built in both scripts. The screens as printed:
`screens.md`. To try by hand: `python tests/demo.py`, with `--first`, `--many` or `--install` for the other screens.

## How it was checked

- The whole suite of the version handed over (7b3ef31), 0 failures everywhere: Windows here 592 checks, WSL 564; GitHub's run 52352832213:
  ubuntu 585, macos-15 586, macos-latest 589, windows 619. Skipped there, on the real hosts: `install` by README's commands (see below), and
  on the two macOS machines a part of `real.py`, as GitHub's limit for their address was used up; ubuntu and windows did that part.
- `breaking_off_git`, which failed now and then before the last fix: 8 of 8 on Windows, all at once.

- By hand, in a console without a window, through the starter: interactive cmd, PowerShell 5.1 and pwsh; Ctrl+C at a question and while
  it searches. The prompt comes back, cmd does not ask about the batch job, the console's modes are as before. `irm | iex` in 5.1 and pwsh,
  Ctrl+C while something is downloaded, put in place, turned off and while git fetches are in the suite.
- Not tried: a window that a person looks at (Windows Terminal, JetBrains, iTerm), the window of Git Bash, bash 3.2 by hand. A Ctrl+C in the
  middle of moving the files themselves: only the scheduler's call just before it, under the same hold.
- `real.py` asks README's commands of `main`, where 0.5.0 is: the one with `install` is skipped until 0.6.0 is there.
- The dialogues were read from top to bottom as by a newcomer: nothing in them had to be changed.

**Review**: `general-purpose`, Opus, `high`, three rounds by the same one. All faults were fixed. Not taken: to say, after a Ctrl+C with several
skills, which were not reached; the overlaps named under "Debt". The fixes of the third round
(commit 7b3ef31, a few lines, the cures being the reviewer's own) were not reviewed again, only tested.

## What users get that the text did not say, decided here

- `install` asks only when no program is named; with names it never does, in a terminal neither. The brief wanted both "in a terminal ask" for
  another skill of the name and "no other command ever asks": so with names it is left alone and said.
- `install` of a skill that is on: from the same source the new folder gets the version that the others have, and a newer one goes on
  waiting; "the latest at once" is only for a skill that is not on. Else an agent that adds a program would end the wait for all.
- `install` of a skill that is on from another source is refused, with the command that turns the old one off.
- "Replace it" is kept in the state until the version has waited, for that very text only (`yes HASH FOLDER`, a new line of the state).
- After a Ctrl+C while something is being put in place or turned off, that is finished, said, and the dialogue ends. git alone is broken off
  there: "not finished, it will be tried again by itself".
- A command shown to be copied is the one from the web as long as nothing is on: 0.5.0 showed a path that was deleted at the end.
- Of several repositories' folders with the same skill it asks for the address of one of them.
- A link into a checkout is left out of "all" as before; its number only leads to the explanation, so the advice "choose its number" is given
  for clones alone.

## What of the text is not built as it stands

- "Skipping …: you develop it yourself" does not always come before the question about days: if some of the chosen ones are on, it stands in
  the question what to do.
- A Ctrl+C within a few milliseconds of a question's appearing (macOS, Linux: while the shell starts `dd`) is heard only at the next key.

## Tricky places of the brief

- Traps and subshells: whatever is held runs in a process of its own, the dialogue only notes the key (`note_break`, `heed_break`).
- `irm | iex`: nothing is left in the session, the second runspace is closed in a `finally`; the suite starts it so in 5.1 and pwsh, with a Ctrl+C too.
- GitHub's limit in the middle: what is on is named, with the time when to go on.
- Old guards: the reviewer compared the names of old and new checks and found none lost that still holds.

## Faults of 0.5.0 that came out and are fixed

A start that gave up could delete the state folder of another one that was downloading (macOS, Linux). In a named repository without the skill the dialogue took another skill that lay there.

## Shared things that are new

In `ARCHITECTURE.md` already: "A question", "The screen", "Ctrl+C", "Installing", "A command to be copied", "The programs". For tests:
`tests/terminal.py`, a person at a terminal on all systems (`docs/testing.md`). `ARCHITECTURE.md` is now some 170 lines, over the 150 of the
rules: the part on the choice of the source (some 35 lines) could go to `docs/` if you agree.

## Debt

- Which SKILL.md of a repository is meant is decided in three places by nearly the same ranking: `where`, `moved`, `find_given`.
- `name_it` and `name_new` overlap, and so do the loops of `add_all` and `many_on`.
- In PowerShell a local that has the name of a constant hides it from all that is called. This bit twice here (`$wait`, `$own`); a check
  in the suite, as `tests/names.py` is for sh, would find it.

## Doubtful, or for you

- Names of programs that I could find only one source for: Baidu Comate, PureCode AI, Verdent, Moxby, and LM Studio's folder. Windsurf calls itself
  "Devin Desktop" by now; it stands as Windsurf, as people know it.
- `STATE.md` still has the question about `--force-install`: it is answered.
- The suite leaves an empty key `HKCU\Software\sr-test-<number>` behind on this machine, though it deletes it: Python and PowerShell seem to
  see different copies of the registry when started from the Claude app. I deleted those I noticed; others from before this task (05:27 to
  16:17 on 28 December) are still there and harmless.
- GitHub was short of macOS machines today: a job that gets none ends as a failure without a log. `gh run rerun <run> --failed`.
