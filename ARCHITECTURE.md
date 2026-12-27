# Architecture

Two scripts that do the same, one for each family of systems. An installed copy looks after one skill.

- `skilldir-refresh.sh`: macOS and Linux; POSIX sh, curl, tar.
- `skilldir-refresh.ps1`: Windows; PowerShell 5.1.
- `tests/`: the same scenarios for each.

Both files are laid out alike: settings, folder lists, state, the git host, folders, commands. The names
below are those of the sh script; its twin has the same parts under Verb-Noun names.

## A run

The scheduler starts `~/.skilldir-refresh/<skill>/skilldir-refresh.* run` at login and at 12:00.

1. `state` says it is too early: exit. Almost every start ends here.
2. `ask`: the latest commit, and the last commit that changed the skill's folder. The second one is the
   version, so changes elsewhere in the repository do not count.
3. A version not seen before is only written down.
4. One that has stayed the latest for a week is downloaded, checked and put in every place where the skill
   is. Then the script renews its own copy from it.
5. The date of the next look is written down: in a week, or in a day after a failure.

## Mechanisms

- **Folder lists** (`SHARED`, `OWN`, `ALSO`): the only place where harnesses are named; a new one is a line
  in both scripts. `OWN` is not known to read the shared folder; `ALSO` reads it too, so a second copy there
  would show twice.
- **State** (`read_state`, `write_state`): one line, `next seen installed version`. `next` goes by the
  machine's clock and only decides when to ask; `seen` goes by the host's.
- **Real paths** (`real_path`, `find_targets`): everything is done to the real folder behind the links, once
  for each. A link into a git checkout is left alone: somebody develops skills there.
- **Swap** (`replace`, `finish_swap`): the new folder is prepared beside the old one, then come two renames.
  What was cut short is undone or finished at the next start.
- **Clones** (`replace`): a skill that is a git clone is updated by git, fast-forward only.
- **Lock** (`lock`): one run at a time. `remove` deletes the script's own file, and a run that is waiting
  stops when it sees that.
- **Scheduler** (`schedule_mac`, `schedule_linux`, `Register-Task`): launchd, a systemd user timer, Task
  Scheduler, without administrator rights. A missed start is made up once. On Windows the task goes through
  `conhost --headless`, or a console window flashes.
- **Refusal** (`install`): whatever a silent run needs is checked before anything is installed, because
  later nobody would see an error.

## Until the second version is written

The item `second-version` in `ROADMAP.md` replaces much of this. Do not build on what goes away: settings at
the top of the file, `INSTALL_ALL` and the split into `OWN` and `ALSO`, a copy of the script for each skill,
the swap of a whole folder, the archive of a whole repository.
