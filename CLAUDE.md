# skill-refresher

A background helper that keeps agent skills up to date in the folders of every harness (Claude Code,
Codex, Cursor and others) on Windows, macOS and Linux. What its users are promised: `README.md`.

The repository is public, but nothing has been released: the developer decides when. Write into it only what anyone
may read. A push to `main` that changes a script is an update for everyone who has the program: it renews itself from
there two days later. A tag publishes nothing.

## Rules

- The two scripts are twins: a change in one goes into the other. A test compares their lists and their texts, not what they do.
- No dependencies, no log, no notifications: it is a background helper and must never bother anyone.
- Whatever a person or an agent has the program do, by a command or in the interactive mode, ends with a plain answer: all that has changed,
  and all that was asked for but has not, with the reason.
- `skill-refresher.ps1` stays ASCII: PowerShell 5.1 reads a file without a BOM in the local code page.
- A version that is still waiting must not be downloaded, not even to compare it: the wait is there
  against hacked versions.
- The wait is counted by the git host's own log: a version that has lain there unchanged for so long is put in at once. Where a host has no such
  log or does not answer, it is counted from when we first saw the version, by the host's clock; this count stays, for hosts may come that have no log. A commit's date is set by
  its author and can be forged, the machine's clock can be moved, releases do not exist everywhere.
- No lists and no special cases for particular skills. A narrow sign by which the program itself decides something about a skill or a
  computer is agreed with the developer first: such a thing guesses wrong in silence.
- Linux is systemd only: cron does not make up for missed starts.
- After a push look at the result of the tests on the three systems.

## Map

- `README.md`: for users, and the exact description of behaviour. `SECURITY.md`: what it does to a computer, what it asks of whom, what it guards against and what not.
  A change can make a sentence of either untrue.
- `ARCHITECTURE.md`: the parts, how a run goes, the mechanisms.
- `ROADMAP.md`: planned work. `STATE.md`: what is in progress. `CHANGELOG.md`: for users, the few points of a
  version that make one want it; no fixes, no details.
- `docs/testing.md`: how to run the tests, their traps, what they do not cover.
- `docs/choice.md`: how the source of an installed skill is found and chosen, and why so. Read it before changing the search.
- `docs/hosts.md`: how the hosts are asked, where in its repository a skill is, since when a version has been there. Read it before changing
  a question to a host, the search in a repository or the wait.
- `docs/commands.md`: what `enable`, `install` and the others do and answer, and how texts and commands to be copied are written. Read it before
  changing a command or any text.
- `docs/folders.md`: what is done to a skill's folder, and why so: what stays, what is moved away, breaks, folders under git. Read it before changing
  anything that writes, replaces or deletes there.
- `docs/dialogue.md`: how the program asks a person, and what is seen meanwhile. Read it before changing the dialogue.
- `docs/program.md`: how the program itself is installed, called by its name, started, scheduled, renewed and taken off; the state and the lock; what
  spellings in the `.ps1` must stay. Read it before changing that, and when a bad version is in `main`.
- `docs/research.md`: what was found out about git hosts, the origin of a skill, the wait, schedulers and
  other tools. Look here before asking a host for anything.
- `tests/`, `.github/workflows/`: the tests and their run on GitHub.
- `work/`: working files of the roadmap's items.

@ARCHITECTURE.md
