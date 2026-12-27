# State of the rework

Worktree `../skilldir-refresh-second-version`, branch `second-version`. Read after a compaction: `brief.md`, this file.

## Plan

1. [in progress] `skilldir-refresh.sh` anew.
2. `tests/hosts.py` (a stand-in for all hosts, backed by real git repositories, with a clock of its own) and
   `tests/test.py` (one suite for both scripts). Replaces `tests/test.sh` and `tests/test.ps1`.
3. `skilldir-refresh.ps1`, part by part from the sh.
4. Local runs: WSL (dash, gawk and mawk), PowerShell 5.1, the first command from PowerShell 7.
5. Documents, README in English, the draft corrected.
6. GitHub (ten runs at most, used so far: 0), then the review (Opus, high), fixes, the same reviewer again.

## Decisions of mine, to be named in the report

- State: one text file for each skill, `key value` lines, the first line is the format's number.
- A new version is written down as the target BEFORE its files are put in place, each folder marked `new` until it is
  done: what was cut short is finished even if a newer version has come meanwhile. (The design: written last.)
- "Today's turn" is a calendar day, not 20 hours.
- Leaves a known folder alone if its SKILL.md has less than half of the lines it had: somebody put another skill there.
- Windows: only the `.cmd` is in the folder that is in PATH, the `.ps1` is in `.program\`: PowerShell prefers a `.ps1`
  of the same name, and the policy forbids it.
- Dialogue only when the output is a terminal too: an agent's shell may have /dev/tty.
- First installation is undone if nothing was turned on (`.program/fresh`).

## Facts found out (go into docs/research.md)

- `ls-refs` with `symrefs` names the main branch: `000csymrefs\n`.
- Codeberg lists a folder alone too: `git/trees/{ref}:{path}`.
- Git, raw and the Atom feed serve a renamed repository under its old name without a redirect.
- `gh skill` writes `github-repo`, `github-path`, `github-tree-sha` under `metadata:`; the tree's hash is the exact old list.
