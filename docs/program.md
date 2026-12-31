# The program itself on the user's computer

For whoever changes how the program is installed, called by its name, started, scheduled or taken away. Where its files lie:
`ARCHITECTURE.md`. The names are those of the sh script; the twin has the same parts. What was found out about schedulers and
PATH: `research.md`.

- **The start**: started from anywhere, the script puts itself into the program's folder if there is none there or an older one
  (`VERSION`), and hands the command over to that copy. With the same number the old copy goes on, until it has renewed itself.
- **Called by its name** (`in_place`, `make_known`, `take_out`): set up once, when the first skill is enabled, so that whoever
  takes it out does not get it back. If PATH has `~/.local/bin`, the link there is all; else a marked block goes to the end of the
  file that the person's shell reads, on Windows a folder into the user's PATH. At the end, so that no tool of theirs is hidden by
  it. It is their file: `uninstall` takes out exactly our lines. The answer that enables the first skill says that the program is
  installed now, and what was done for its name (`new_name`); `uninstall` says what of it has gone.
- **Scheduler** (`schedule`, `unschedule`): launchd, a systemd user timer, Task Scheduler, without administrator rights. `TASK` is
  the number of the task's form: with another one every run makes its task anew. `asleep` tells of which skills it will not start,
  with one question for all of them (launchd: one for each); where the scheduler cannot be asked, as over ssh, nothing is claimed.
- **Its own renewal** (`renew`): by the steps of a skill's update, with the hash of its one file for the version; the new script
  has to be sound and not older (`sound`) before it takes the place of the old one.

Easy to break:

- The command from the web is `powershell -NoProfile -Command "…"` on Windows, in README, in the skill and wherever the program shows it. Do not shorten it: Windows Defender takes
  `powershell -c "irm … | iex"` for a trojan when it is typed into the command prompt (`research.md`). The job `defender` at GitHub starts README's commands with Defender on; if it fails, look for another spelling at once.
- On Windows only the starters may lie in the PATH folder. Not the script: PowerShell takes a `.ps1` of the same name first, and
  the usual policy forbids it. Not the skills' folders: one of them has the program's name, and so has the starter for Git Bash,
  which finds no `.cmd` by its bare name. WSL sees that one too, through Windows's PATH, and it refuses there. The `.cmd` begins
  with `(goto)`, which ends the file before the program starts; else `uninstall` makes cmd complain that the batch file cannot be
  found.
- On macOS a run started by launchd must not load its own task anew: that ends the run. It only rewrites the file.
