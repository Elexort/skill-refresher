# skilldir-refresh

A background helper that keeps agent skills up to date in the folders of every harness (Claude Code,
Codex, Cursor and others) on Windows, macOS and Linux. What its users are promised: `README.md`.

The repository is private and is meant to become public once the user says so: write into it only what
anyone may read. A push or a tag publishes nothing.

## Rules

- The two scripts are twins: a change in one goes into the other. The tests compare only the folder lists.
- No dependencies, no log, no notifications: it is a background helper and must never bother anyone.
- `skilldir-refresh.ps1` stays ASCII: PowerShell 5.1 reads a file without a BOM in the local code page.
- A version that is still waiting must not be downloaded, not even to compare it: the wait is there
  against hacked versions.
- The wait is counted from when we first saw a version, by the git host's clock. A commit's date is set by
  its author and can be forged, the machine's clock can be moved, releases do not exist everywhere.
- Linux is systemd only: cron does not make up for missed starts.
- After a push look at the result of the tests on the three systems.

## Map

- `README.md`: for users, and the exact description of behaviour.
- `ARCHITECTURE.md`: the parts, how a run goes, the mechanisms.
- `ROADMAP.md`: planned work. `STATE.md`: what is in progress. `CHANGELOG.md`: what changed for users.
- `docs/testing.md`: how to run the tests, their traps, what they do not cover.
- `docs/research.md`: what was found out about git hosts, the origin of a skill, the wait, schedulers and
  other tools. Look here before asking a host for anything.
- `tests/`, `.github/workflows/`: the tests and their run on GitHub.
- `work/`: working files of the roadmap's items.

@ARCHITECTURE.md
