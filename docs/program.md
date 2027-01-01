# The program itself on the user's computer

For whoever changes how the program is installed, called by its name, started, scheduled or taken away. Where its files lie:
`ARCHITECTURE.md`. The names are those of the sh script; the twin has the same parts. What was found out about schedulers and
PATH: `research.md`.

- **The start**: started from anywhere, the script puts itself into the program's folder if there is none there or an older one
  (`VERSION`), and hands the command over to that copy. What was noted of a version that waits is forgotten then (`.program/state`):
  it may be this very one, or older. With the same number the old copy goes on, until it has renewed itself.
- **Called by its name** (`in_place`, `make_known`, `take_out`): set up once, when the first skill is enabled, so that whoever
  takes it out does not get it back. If PATH has `~/.local/bin`, the link there is all; else a marked block goes to the end of the
  file that the person's shell reads, on Windows a folder into the user's PATH. At the end, so that no tool of theirs is hidden by
  it. It is their file: `uninstall` takes out exactly our lines. The answer that enables the first skill says that the program is
  installed now, and what was done for its name (`new_name`); `uninstall` says what of it has gone.
- **Scheduler** (`schedule`, `unschedule`): launchd, a systemd user timer, Task Scheduler, without administrator rights. `TASK` is
  the number of the task's form: with another one every run makes its task anew, and on Windows the starters that are there too (`Update-Starters`). `asleep` tells of which skills it will not start,
  with one question for all of them (launchd: one for each); where the scheduler cannot be asked, as over ssh, nothing is claimed.
- **Its own renewal** (`renew`): by the steps of a skill's update, with the hash of its one file for the version; the new script
  has to be sound and not older (`sound`) before it takes the place of the old one.

Easy to break:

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
