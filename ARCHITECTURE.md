# Architecture

One program, written twice: two scripts that do the same, one for each family of systems.

- `skill-refresher.sh`: macOS and Linux; POSIX sh, curl and the usual small tools.
- `skill-refresher.ps1`: Windows; PowerShell 5.1.
- `skills/skill-refresher/SKILL.md`: the skill that tells agents how to use the program.
- `tests/`: one suite for both.

Both scripts are laid out alike: constants and folder lists, state, the hosts, the history of a SKILL.md, folders, an
update, the scheduler, commands, the dialogue, the start. The names below are those of the sh script; its twin has the
same parts under Verb-Noun names.

## Where things are on the user's machine

- `~/.skill-refresher/`: the program (`skill-refresher.sh`; on Windows the starter `skill-refresher.cmd`, the script is in
  `.program\`), and the link `~/.local/bin/skill-refresher` or the folder's entry in the user's PATH.
- `~/.skill-refresher/.program/`: the program's own state. The folder `fresh` is there until the first skill is on, with a
  mark for each start that is going on; if none is turned on, the last of them leaves nothing.
- `~/.skill-refresher/<skill>/`: `state`; `SKILL.md`, the last one installed; `lock`; on macOS `<skill> updates`, a link to
  the program under the name that System Settings show.
- One task of the scheduler for each skill.

## A run

The scheduler starts `run <skill>` at login and at noon.

1. `state` has today's date: exit, before anything else is done. Almost every start ends here.
2. `renew`: the program itself, by the steps below.
3. `learn`: the latest commit of the repository; if it is another one than last time, the repository's present name and the
   list of the skill's files. The hash of that list is the version. A new one is only written down, with the host's time.
4. `look`: which folders have this very skill.
5. `settle`: when the version has waited, compare, download what differs, check by hash, put in place.
6. The date is written down. After a network failure it is not: two more attempts, then the next start.

## Mechanisms

- **Folder lists** (`SHARED`, `OWN`, `ALSO`): the only place where harnesses are named; a new one is a line in both
  scripts. `OWN` is not known to read the shared folder, so `--force-install` puts the skill there too; `ALSO` reads it,
  so a second copy there would show twice.
- **Folders that a variable moves** (`MOVED`, `note_moved`, `folders`; `Save-Moved`, `Get-Folders`): a start by the scheduler has no
  variables of a shell, so `add`, `add-all` and the dialogue write the folders down in `.program/folders`. Whatever goes over the
  folders asks `folders`, not the lists.
- **The name** (`NAME`) and **the hosts' address** (`WEB`) are one constant each. The tests replace `WEB`.
- **State** (`load`, `save`): lines "key value" after the number of the format; the comment above them says what each key
  means. `save` writes nothing once the skill has been removed, even if it was turned on anew: this is how `remove` stops a
  run that is going on.
- **The hosts** (`api`, `raw`, `refs`, `list`, `logged`): all that differs between the three is here. GitHub and GitLab are
  asked by the repository's number, Codeberg's is compared (`about`): so a renamed one goes on, and one made anew under the
  old name does not.
- **One moment** (`moment`, `current`): the commit and the list come from different requests, and the author may push between
  them. Whatever needs both asks here, not `refs` and `list` by itself; otherwise a version passes for as old as the
  commit before it.
- **Is there no such repository?** (`no_repository`): after too many questions GitHub says 401 to a POST of git for all of them.
  So a 401 or 404 to a POST counts only if a GET says so too, else it is a refusal, like 429.
- **How old is it** (`before`, `old_enough`): by the host's own log only. It answers with the oldest state for a repository
  or a branch younger than the time asked for, so the age of both is checked too.
- **Proof** (`proved`): is this SKILL.md a version that the source ever had? Its history, then each version's hash. The
  quick question of `had_it` ("do you have this file?") only drops candidates: GitHub answers yes for forks as well.
- **Candidates** (`search`): the first five of each search place and the repositories already read for another skill; the rest
  are asked only if none of these is proved, because the quick question has a limit too.
- **The order of sources** (`rank`; `Get-Ranked`): which of several proved ones is taken. One function, because the rule is
  expected to change.
- **Which copies are ours** (`ours`): a SKILL.md of a known version; one that a person has edited, if most of the lines
  are still there; the record left by `gh skill`; else the proof. The answer for a folder left alone is kept by
  the hash of its SKILL.md, or its history would be gone through every day.
- **Placing** (`prepare`, `plan`, `place`): the new version is written into the state before the first file is replaced, and
  folders are marked `new` until they have it: so what was cut short is finished by the next run, even if a newer version
  has come out. Files are prepared in `<skill>/.skill-refresher/` and moved one by one, SKILL.md last. Only files of a
  version's list are ever replaced, and only unchanged ones of an earlier list deleted.
- **Clones** (`pull`): git updates them, fast-forward only, after the list has been checked.
- **Checkouts behind a link** (`by_link`) are left alone: somebody develops skills there.
- **Lock** (`lock`): one for each skill and one for the program. Nothing is locked while a run waits between attempts.
- **Scheduler** (`schedule`, `unschedule`): launchd, a systemd user timer, Task Scheduler, without administrator rights.
  `TASK` is the number of the task's form: with another one every run makes its task anew.
- **Refusal** (`able`): whatever a silent run needs is checked before anything is installed, because later nobody would
  see an error.
- **The start**: started from anywhere, the script puts itself into the shared folder if there is none there or an older
  one (`VERSION`), and hands the command over to that copy.

## Easy to break

- The sh script has no local variables: a function that calls another must not count on `h`, `n`, `k`, `f`, `d`, `p`, `r`
  after the call, and work on another skill begins with `new_skill`. In PowerShell a parameter hides a constant of the same name from everything that is called
  (`-Own` hid the list `$Own`).
- The whole script is one block, so that half a download does nothing. In `irm | iex` it runs inside the user's own
  session: no `exit`, no `$script:` variables, no preferences changed outside the block.
- On Windows only the `.cmd` may lie in the PATH folder: PowerShell takes a `.ps1` of the same name first, and the usual
  policy forbids it. The `.cmd` begins with `(goto)`, which ends the file before the program starts; else `uninstall`
  makes cmd complain that the batch file cannot be found.
- On macOS a run started by launchd must not load its own task anew: that ends the run. It only rewrites the file.
