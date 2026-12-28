# Changelog

What changes for those who use it. Nothing has been released yet: the versions before 1.0 are for trying out.

## 0.5.0

- One program with commands and a dialogue instead of a script for each skill: `add`, `add-all`, `status`, `remove`,
  `remove-all`, `uninstall`.
- Finds out where an installed skill is from: only from sources that have published that very copy, and of these the one
  that was the first and has had the skill the longest. Stars and installs do not count.
- Asks once a day. A new version is installed when it has waited 2 days, or 0 to 30 of your choice.
- Follows a skill that its author has moved to another folder of the repository.
- `status` says so if a skill's task was switched off in the system's scheduler.
- Compares files and replaces only those that have changed. Files of your own in the skill's folder stay.
- Updates only copies from the source given; another skill of the same name is left alone.
- `--force-install` for authors: puts the skill into every program on the computer at once.
- Renews itself. `--version` and `status` tell which version it is.
- A small skill tells agents how to use the program.
- Works on Windows 10 1809 and newer, macOS, and Linux with systemd, with public repositories on GitHub, GitLab and
  Codeberg.
