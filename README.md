# skilldir-refresh

A small script to embed in an agent skill's repository, so that the skill can keep itself up to
date in every harness (Claude Code, Codex, Cursor and others) on the user's machine.

- `skilldir-refresh.ps1`: Windows 10 1809 and newer, the built-in PowerShell, Task Scheduler.
- `skilldir-refresh.sh`: macOS (`launchd`) and Linux with systemd; needs `curl` and `tar`.

There is nothing else to install. Where something it needs is missing, it says so and installs nothing.

## Embedding

1. Copy both files anywhere into the skill's folder.
2. Edit the settings at the top of both: the repository, the skill's folder in it, the skill's name.
   Links that lead out of that folder are not allowed in it: a version with one is never installed.
3. Offer it as an option, off by default, for example `--setup-autoupdate`, which runs:

```
sh skilldir-refresh.sh install
powershell -ExecutionPolicy Bypass -File skilldir-refresh.ps1 install
```

`remove` in place of `install` unschedules it and deletes its files. The repository must be public,
on GitHub, GitLab or Codeberg. To try your settings, turn `SAFE_MODE` off, then `install` and `run`: the
skill is replaced at once. With it on, the first download comes only after a week.

## What it does

- Wakes once a day and at login. Goes online once a week, or a day after a failure.
- Asks the git host which commit last changed the skill's folder. A new version is only noted, not
  downloaded. It is installed when it has stayed the latest for a week, by the host's clock. So a
  hacked version that is noticed and fixed within the week never reaches the disk.
- Replaces the skill's whole folder wherever a known harness has the skill. **Local changes in it are
  lost.** To keep yours, copy the skill under another name. A git clone is updated by git instead,
  which refuses if there are conflicting changes; a link into a git checkout is left alone.
- Passes over a version that has no `SKILL.md` or has links that lead out of the skill's folder.
- With `INSTALL_ALL` on, also adds the skill to the harnesses that lack it. One installed later gets it
  with the next version.
- Works silently, for one user, without administrator rights. If the skill has been deleted
  everywhere and `INSTALL_ALL` is off, it removes itself.
- Updates its own copy from the new version of the skill.

Its files are in `~/.skilldir-refresh/<skill>/`.

The folder list started from the one in [skills](https://github.com/vercel-labs/skills) (MIT).

## Tests

`sh tests/test.sh` and `tests/test.ps1` use a temporary home folder and the network. With `schedule`
(`-Schedule`) they also try the real scheduler in your real home, under the name `test-skill`.
