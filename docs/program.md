# The program itself on the user's computer

For whoever changes how the program is installed, called by its name, started, scheduled or taken away. Where its files lie:
`ARCHITECTURE.md`. The names are those of the sh script; the twin has the same parts. What was found out about schedulers and
PATH: `research.md`.

- **The start**: started from anywhere, the script puts itself into the program's folder if there is none there, an older one
  (`VERSION`) or a damaged one (`sound`), and hands the command over to that copy. What was noted of a version that waits is forgotten then (`.program/state`):
  it may be this very one, or older. With the same number the old copy goes on, until it has renewed itself.
- **Called by its name** (`in_place`, `make_known`, `take_out`): set up when a skill is enabled and the link, on Windows a starter in our own folder, is not there: with the first skill, and again if that was deleted. Whoever takes out only
  our lines or the entry in PATH does not get them back, as long as the link or the starters are there. If PATH has `~/.local/bin`, the link (the starters) there is all; else a marked block goes to the end of the
  file that the person's shell reads, on Windows a folder into the user's PATH. At the end, so that no tool of theirs is hidden by it. So where the name starts somebody else's program already, PATH is left
  alone, and the answer says so. On Windows `Get-NameIn` looks through the PATH that new windows get, and keeps the result, for that takes a while; then there are no starters in `~/.local/bin` either. In the sh script the link is always made where its place is free, so that
  the full path that README names holds, and `command -v` is asked only then: in WSL our own starter for Windows is in PATH too, mostly behind `~/.local/bin`, and a new Ubuntu puts that folder into PATH at the next login. The price: the link hides a stranger's program of the
  name that comes later in PATH.
  The link leads to the program by a path within the home folder, so that it holds when that is moved or renamed; one that leads nowhere is ours if it ends in our file (`our_link`).
  The answer that enables the first skill says that the program is installed now, and what was done for its name (`new_name`).
- **A command to be copied** (`how`) is the name where it starts ours, else the full path. On Windows a path that needs quotes is given to `powershell … -File "…"`: PowerShell wants `&` before a quoted path, and the command prompt does not take that.
  A home folder with `$` or a backtick in its name is out of reach of any form that both read.
- **Scheduler** (`schedule`, `unschedule`, `tasks`): launchd, a systemd user timer, Task Scheduler, without administrator rights; a task for each skill, at login and at noon. `TASK` is
  the number of the task's form: with another one every run makes its task anew, and on Windows the starters that are there too (`Update-Starters`). `asleep` tells of which skills it will not start,
  with one question for all of them (launchd: one for each); where the scheduler cannot be asked, as over ssh, nothing is claimed, and `schedule` loads the task if launchd does not list it. A task that a person has switched off is switched on only by a command that enables the skill.
  - One start for all skills has been looked at and refused by the developer (January 2027). What a task for each costs is known and accepted: on Windows each run holds 55 MB, for up to eleven minutes as long as no host answers; each start leaves its
    entries in PowerShell's log; and skills of one collection ask the same questions, each for itself.
  - macOS tells the person of a new background item whenever a file in `LaunchAgents` is written, even with the same text. They are to see that once for each skill, when they enable it. So `schedule` keeps a file that says what it should, and loads only what
    is not loaded, or was not started for a week (`overdue`: the remark in `status` names `enable` for that). For the same reason do not raise `TASK` in the sh script without need: it would bring everybody a message for each skill.
  - systemd: the person's own is asked where it is (`RUNS`) and where its units lie (`units`), whatever the shell says: after `su`, in cron or with a variable of one window only, `XDG_RUNTIME_DIR` and `XDG_CONFIG_HOME` name other places than it knows.
  - Windows: the starts after login are 20 seconds apart, by when the skills were enabled, and from the sixteenth skill on they share the places (`Get-PlaceInLine`). Noon is written without a zone: with one, as `New-ScheduledTaskTrigger` makes it, it is
    another hour in summer and after a journey.
- **Taking it all off** (`uninstall`): goes by what is there, not by what we have written down: the tasks that the scheduler has under our name (on Windows those of this user: other people's have the same beginning), the link or the starters, our lines in every
  file that `shell_file` could have named, the entry in PATH. So it works when `~/.skill-refresher` was deleted by hand before, or the copy there is damaged; then the script that was started does it, also through a pipe. If nothing at all is there, it says so.
  Those files are the person's: exactly our lines are taken out. Our own skill goes too where its files are still as we have put them there (`take_own_skill`); `disable` leaves a note for that in `.program/own_skill`, for afterwards nothing else would know it. Where it was edited, or nothing is written down of it any more, its folder is named. Our note in it is no edit; it stays, alone, while files of the person's are where it says. Every other skill stays.
- **Its own renewal** (`renew`): by the steps of a skill's update, with the hash of its one file for the version; the new script
  has to be sound and not older (`sound`) before it takes the place of the old one. Once a day for the computer, by whichever skill's run comes first, always after `WAIT` days. What was not sound is not tried again (`refused`).
  The copies that people have can take a new version only if it keeps three things: its name at the root of the repository; `VERSION=x.y.z` within the first nine lines of the sh script, `$Version = 'x.y.z'` as a line of its own in the twin; and that the
  system's own shell can read it. Without one of them everybody stays with the old version until they start the new one from the web. Only `status` says so, and of a file that is gone not even that.

## State and lock

What the keys of a state mean stands above `load`, which folder holds it in `ARCHITECTURE.md`.

- `save` writes nothing once the skill's updates have been disabled, even if they were enabled anew: this is how `disable` stops a run that is going on.
- The first line of a state is its form, `2`; there is no other yet. Whoever changes it first teaches `whole_state`, `restore` and `load` to take the former one and turn it into the new, or every skill of everybody counts as not enabled. A new key needs no new
  form: it goes into `KEYS` (`$Keys`), a list into `LISTS`, in the twin into `$Lists` and with a line of its own into `Read-State` and `Save-State`. One that says which version is there has to be among what `restore` leaves out, for that keeps every line that it does not know.
- **A state that is not whole** (`whole_state`, `restore`): a power cut may leave one empty or cut short. `whole_state` alone says whether it is, and before anybody reads it `restore` takes from `state.before` what a
  person has decided (source, folders, days) and what the author had before. Which version is there and which is the latest it forgets, and the next check asks anew, for an older state knows only an older version. What then counts for
  the folders: `folders.md`, "What was broken off". `save` keeps as `state.before` the state as it was when the start came, and makes it at once anew when a command has changed what was decided (`decided`). If there is none either, the skill counts as
  not enabled everywhere, `status` says so, and `enable` begins anew.
- **The lock** is on Windows a file that is held open: it is free as soon as its start has ended. In the sh script it is a link that names the process, the computer and, on Linux, the space of process numbers that is meant, for the home folder may be on
  several computers or in a sandbox. Whether a start of elsewhere still lives nobody can ask, so such a lock holds for an hour. What `let_go` does for a `disable` that could not wait any longer: `folders.md`.

## Easy to break

- The command from the web is `powershell -NoProfile -Command "& ([scriptblock]::Create((irm …)))"` on Windows, with or without words after the brackets, in README, in the skill and wherever the program shows it. Do not shorten
  it, neither to `-c` nor to `irm … | iex`: Windows Defender takes those for a trojan, above all where another program starts them by `cmd /c` (`research.md`). The job `defender` at GitHub starts README's commands with Defender on; if it
  fails, look for another spelling at once.
- The task on Windows is `conhost.exe --headless "…\powershell.exe" … -File "…"`, and stays so in just this form. Companies have rules against it, but every other way without a window is worse or refused, and Elastic's guard lets exactly
  `--headless` with `-File` pass (`research.md`, "Guards").
- Each start of the installed copy on Windows, by the task, a starter or the hand-over, asks for the execution policy that `$Policy` names, and nobody else decides it: `RemoteSigned`, for our file never has the mark of the web, and a command line that asks for
  less is less suspicious; `Bypass` only where the home folder is on a share, for RemoteSigned refuses files from some of them and the updates would stop in silence. Who changes the text of the task or of a starter raises `$Task`, and
  lets `Test-Starter` know the former text, or an update takes our own starters for somebody else's and `uninstall` leaves them.
- Six words in the `.ps1` make Windows mark its text as suspicious in its own log: `Bypass`, `Add-Type`, `MemoryStream`, `ExpandString`, `Cryptography`, `TransformFinalBlock`. They stay: the script needs them, nobody is told, and to write
  around them would be hiding.
- At the top of the `.ps1` one call of .NET is tried before anything else: where App Control or AppLocker restrict PowerShell, every such call ends the script with an error that tells a person nothing. Before it, and in what is said then, only what
  the Constrained Language allows: constants, commands, `exit`. README's command cannot say the sentence there: PowerShell refuses `[scriptblock]::Create` before it has read a word of ours. `uninstall` cannot work there either, so the sentence names all that is to be
  deleted by hand: whoever puts something of ours in another place changes it too.
- A starter names the script by the home folder (`%USERPROFILE%`, `$USERPROFILE`), not by its own place: typed in quotes and found through PATH, a `.cmd` has the current folder for its own (`%~dp0`).
- The language of Windows: PowerShell compares, replaces and looks up in tables by the rules of the person's language, and in Turkish `I` and `i` are two letters. One line at the top of the `.ps1`, before its first table, sets that aside for the whole run, as
  `LC_ALL=C` does in the sh script; the last lines put it back. So nobody need think of it in any single comparison.
- On Windows only the starters may lie in the PATH folder. Not the script: PowerShell takes a `.ps1` of the same name first, and
  the usual policy forbids it. Not the skills' folders: one of them has the program's name, and so has the starter for Git Bash,
  which finds no `.cmd` by its bare name. WSL sees that one too, through Windows's PATH, and it refuses there. The `.cmd` begins
  with `(goto)`, which ends the file before the program starts; else `uninstall` makes cmd complain that the batch file cannot be
  found.
- On macOS a run started by launchd must neither load its own task anew nor take it off: either ends the run. It only rewrites the file, and if the skill's
  updates have been disabled it takes the task off as the last thing of all (`off_launchd`).

## When a bad version is in `main`

- Put a corrected one there with a higher `VERSION`, even if it is only the former text again: a copy takes no version with a lower number, so a plain
  `git revert` reaches nobody who has the bad one already.
- In the first two days nobody has got it by renewal, only those who have started it from the web since. A new text begins the wait anew, so all the others are
  spared.
- Whoever has it gets the corrected one by itself two days after the push, as long as the daily start still comes as far as `renew`. The wait cannot be shortened
  from afar, on purpose: whoever has broken into the repository could do the same. README's command from the web helps at once.
- A version that cannot renew itself any more is out of reach, and those who have it are not told, for the program never speaks up. So no script goes into `main`
  before `the_program_itself` in `tests/test.py` has passed on all three systems: this very script takes a next version there, and refuses a broken and an older one.
