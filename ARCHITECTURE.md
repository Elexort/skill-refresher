# Architecture

One program, written twice: two scripts that do the same, one for each family of systems.

- `skill-refresher.sh`: macOS and Linux; POSIX sh, curl and the usual small tools.
- `skill-refresher.ps1`: Windows; PowerShell 5.1.
- `skills/skill-refresher/SKILL.md`: the skill that tells agents how to use the program.
- `tests/`: one suite for both; `terminal.py`, a person at a terminal; `demo.py`, the dialogue to try by hand.

Both scripts are laid out alike: constants and folder lists, state, the hosts, the history of a SKILL.md, the search, the
choice, folders, an update, the scheduler, commands, installing a new skill, the screen, the dialogue, the start. The names below are those of the sh script; its twin has the
same parts under Verb-Noun names.

## Where things are on the user's machine

- `~/.skill-refresher/`: the program, `skill-refresher.sh`, and the link `~/.local/bin/skill-refresher` to it. On Windows it
  is `.program\skill-refresher.ps1`, and `.bin\`, which is in the user's PATH, has the starters: `skill-refresher.cmd` and,
  for Git Bash, `skill-refresher`.
- `~/.skill-refresher/.program/`: the program's own state. The folder `fresh` is there until the first skill is on, with a
  mark for each start that is going on; if none is turned on, the last of them leaves nothing.
- `~/.skill-refresher/<skill>/`: `state`; `SKILL.md`, the last one installed; `lock`; on macOS `<skill> updates`, a link to
  the program under the name that System Settings show.
- One task of the scheduler for each skill.

## A run

The scheduler starts `run <skill>` at login and at noon.

1. `state` has today's date: exit, before anything else is done. Almost every start ends here.
2. `renew`: the program itself, by the steps below.
3. `learn`: the latest commit of the repository; if it is another one than last time, the last commit of the skill's folder, by a
   feed that is not counted; if that is another one too, the repository's present name and the list of the skill's files. The hash of that list is the version. A new one is only written down, with the host's time.
4. `look`: which folders have this very skill.
5. `settle`: when the version has waited, compare, download what differs, check by hash, put in place.
6. The date is written down. After a network failure it is not: two more attempts, then the next start.

## Mechanisms

- **The programs** (`SHARED`, `OWN`, `ALSO`): the only place where harnesses and their folders are named; a new one is a line in both
  scripts, "folder name". `OWN` is not known to read the shared folder, so `install` offers it by its own name; `ALSO` reads it,
  so a second copy there would show twice: such a program is given the shared folder. Whoever asks for a program goes by `programs`
  (all), `places` (those `install` offers here), `match` (by the names a person writes) and `is_here`: a program is on this computer if
  something besides skills lies in its folder, because installers of skills make the folders of programs that are not.
- **Folders that a variable moves** (`MOVED`, `note_moved`, `folders`; `Save-Moved`, `Get-Folders`): a start by the scheduler has no
  variables of a shell, so every command that turns something on writes the folders down in `.program/folders`, each with the folder of the list that it stands for. Whatever goes over the
  folders asks `folders`, not the lists.
- **The name** (`NAME`) and **the hosts' address** (`WEB`) are one constant each. The tests replace `WEB`.
- **State** (`load`, `save`): lines "key value" after the number of the format; the comment above them says what each key
  means. `save` writes nothing once the skill has been removed, even if it was turned on anew: this is how `remove` stops a
  run that is going on.
- **The hosts** (`api`, `raw`, `refs`, `list`, `logged`, `pushed`, `branch_born`): all that differs between the three is here. GitHub and GitLab are
  asked by the repository's number, Codeberg's is compared (`about`): so a renamed one goes on, and one made anew under the
  old name does not.
- **Many files at once** (`many`, `codes`; `Send-Many`): the only way to ask for more than one. Half an answer counts as none: what
  broke off is deleted, and `unanswered` names whatever got neither 200 nor 404. Whoever calls it looks there.
- **One moment** (`moment`, `current`): the commit and the list come from different requests, and the author may push between
  them. Whatever needs both asks here, not `refs` and `list` by itself; otherwise a version passes for as old as the
  commit before it.
- **Is there no such repository?** (`no_repository`): after too many questions GitHub says 401 to a POST of git for all of them.
  So a 401 or 404 to a POST counts only if a GET says so too, else it is a refusal, like 429.
- **Has the folder changed?** (`touch_of`, the state's `touched`): in a busy collection there is a new commit every day, and two
  counted requests a skill for each would be too many. Only the same entry of GitHub's feed as last time ends the check; anything
  else, no answer too, goes the long way. The feed is asked at the commit, not at the branch, so it cannot lag behind.
- **A skill that has moved** (`moved`, the state's `there`): looked for in its repository, once for each new commit: the
  same file, a folder of its name, its name inside. Of several that fit equally well none is taken, "the only skill there"
  is never enough, and one with another text that was already there beside ours is another skill (`newcomers`; this is why
  every check moves `version_at` or `waiting_at` on). Rather "removed" than somebody else's skill over the user's copy.
  `path` is the folder of the installed version, `there` that of the latest one: until the latest is installed, unfinished
  copies are completed from the old folder. What has only been moved has the same version and does not wait.
- **Who asks** (`asking`): only the dialogue, and `install` when no program is named. No other command ever does, not in a terminal
  either: agents run commands in a real one and would hang. `turn_on` itself never asks: what a person has agreed to replace is in
  `$T/agreed` (`$G.Agreed`) before it is called, what is to be installed anew in `$T/into`. The yes is kept in the state (`yes`, by the
  hash of what was there) until it is done: the version may have to wait.
- **A question** (`question`, `row`, `under`, `reply`; `New-Question`, `Add-Row`, `$G.Ask`, `Read-Reply`): the only way to ask. It
  numbers the rows, reads one number, several, days or an address, repeats itself after a wrong answer and gives back "back" for -1,
  Esc and the end of the input; `help` names the function that explains the question. Each screen is a loop of its own in which
  "back" returns 1 to the one before it. Something new to ask copies `ask_days`, the simplest.
- **The screen** (`busy`, `calm`, `tell`; `Show-Busy`, `Hide-Busy`, `Write-Out`): `busy` says what is being done on a line that moves, and
  does nothing where nobody asks. Whatever is written meanwhile goes through `tell`, or it lands in that line. Whatever may take more
  than a second sets its own `busy`. `leave` gives the terminal back as it was.
- **Installing** (`install`, `survey`, `room`, `on_from`): the latest version comes at once only to one that is not on yet; to one that is, a
  new folder gets what the others have, and nothing is looked at that waits. From another source than now it is refused.
- **Ctrl+C** (`hold`, `release`; `Suspend-Break`, `Resume-Break`): all that needs the network is downloaded before the skill is written
  down, so until then a break leaves nothing; from there until the files are in place, and while a skill is being turned off, it is held:
  what was begun is finished, the dialogue says how it went and leaves (`note_break`, `heed_break`; `Assert-NotBroken`). Only git may be broken off there: a
  clone is whole at any moment, and `outcome` says "not finished" until the next start.
- **An address that a person pastes** (`find_given`): only the skill in hand is looked for there, by its text, then by its name;
  `judge` says which copies are not from there, and only a person may have them replaced (`agree`).
- **A command to be copied** (`how`): every text that shows one asks here. While nothing is on yet it is the one from the web: the
  program goes away when it ends.
- **How old is it** (`before`, `old_enough`): by the host's own log only. It answers with the oldest state for a repository
  or a branch younger than the time asked for, so the age of both is checked too. GitLab's log is its list of pushes (`pushed`).
- **How long to wait** (`WAIT`, `wait_ends`): the default is one constant. The wait ends three hours short of whole days: with
  one check a day, a few minutes earlier than the day before, it would end a day late.
- **Proof** (`proved`): is this SKILL.md a version that the source ever had? Its history, then each version's hash. The quick
  question of `had_it` ("do you have this file?") only drops candidates: GitHub answers yes for forks as well. What was read of a
  history stays (`$T/past.*`; `$G.Past`) and is read on from there (`further`): the choice needs the same.
- **Candidates** (`candidates`; `Get-Candidates`): the first five of the catalogue by installs, by stars and by the repository's
  birthday, the first five of each host's search, the links in SKILL.md, the repositories already read for another skill. By
  installs alone, five copies with bought installs would push the author out. The rest are asked only if none of these is
  proved, because the quick question has a limit too; of those that have the file, again the first five by each sign.
- **Reading ahead** (`read_ahead`): the first part of the history of all candidates at once, from addresses that are not counted
  among GitHub's 60 requests an hour. A repository may keep the skill in several folders, each with its own text: all folders of
  its name are looked at (`other_folders` does it for the unusual ones). Reading ahead only fills what `locate` and `proved` would
  read one by one; without it the result is the same, but slower and dearer.
- **A list cut short** (`cut_short`): GitHub does not name all files of a very large repository. What it names is searched, the
  recorded folder is asked for by itself; a file missing from such a list does not mean that it is gone.
- **The choice of the source** (`choose`; `Select-Proved`): it names one of the proved sources or nobody: the one that was the
  first to show this very version, if its owner has the oldest folder of the skill too, and has had it for 30 days. Else a person
  chooses.
  - What SKILL.md links to does not decide: the author may have another name now, and the old one be a stranger's. But if somebody
    that it links to has published the skill too and the log names another owner, nobody is chosen. For that such a source stays
    among the proved ones whatever comes: young, a fork, or found under its present name as well. A fork that stays so is not
    chosen itself if its parent had the version and has removed it: then there is nothing to compare it with.
  - A fork on GitHub gives way to its parent (`give_way`), also to one that has removed the skill, and to nobody else: an author may
    publish in a fork of somebody's collection. It costs a counted request, so only those forks are asked that would be chosen, that
    claim to be earlier than all others, or, when nobody would be chosen, that may be the reason.
  - Both signs are needed. The first with this version may be a contributor whose change the author has merged later: the
    younger folder gives them away. The oldest folder may be one kept ready under a fitting name: it did not have this version
    first. No copy can be earlier than the original in the host's own log, unless the author has made the repository or its main
    branch anew: then the log begins there. A main branch made anew is noticed (`young_branch`), and with older commits in it than
    the winner's a person chooses; a repository made anew is not.
  - Installs and stars decide nothing, not even between equals: they are bought. Nor do the dates of commits, which anyone
    writes at will: they only say at what time to ask the log (`claims`), and the log's answer counts (`had_then`).
  - Of a version that has been replaced since, the log is asked for a time while it was the present one. "This version or a
    later one" is not enough: it can be forged.
  - No answer is not a no: with one of them silent nobody is chosen, or the author's bad minute would be a copy's chance. So
    whoever has the file, by the quick question, leaves the search only as `proved`, `similar`, `lost`, `unseen` (too many files)
    or silent (`mute`); what the log does not tell is `untold`. Dropping a candidate in any other way lets a copy win. The one
    exception is taken knowingly: GitLab refuses whole networks for hours, so what only its search has found is left out if it
    refuses.
- **Which copies are ours** (`ours`): a SKILL.md of a known version; one that a person has edited, if most of the lines
  are still there; the record left by `gh skill`; else the proof. The answer for a folder left alone is kept by
  the hash of its SKILL.md, or its history would be gone through every day.
- **Placing** (`prepare`, `plan`, `place`): the new version is written into the state before the first file is replaced, and
  folders are marked `new` until they have it: so what was cut short is finished by the next run, even if a newer version
  has come out. Files are prepared in `<skill>/.skill-refresher/` and moved one by one, SKILL.md last. Only files of a
  version's list are ever replaced, and only unchanged ones of an earlier list deleted.
- **Clones** (`pull`): git updates them, fast-forward only, after the list has been checked. "All" takes them like any other skill,
  but for what the person works on (`own_work`): a clone with a commit of theirs, and nothing but a link into a checkout.
- **Checkouts behind a link** (`by_link`) are left alone: somebody develops skills there.
- **Lock** (`lock`): one for each skill and one for the program. Nothing is locked while a run waits between attempts.
- **Scheduler** (`schedule`, `unschedule`): launchd, a systemd user timer, Task Scheduler, without administrator rights.
  `TASK` is the number of the task's form: with another one every run makes its task anew. `off` tells `status` that it will
  not start; where the scheduler cannot be asked, as over ssh, nothing is claimed.
- **Refusal** (`able`): whatever a silent run needs is checked before anything is installed, because later nobody would
  see an error.
- **The start**: started from anywhere, the script puts itself into the program's folder if there is none there or an older
  one (`VERSION`), and hands the command over to that copy. So raise `VERSION` in both scripts with every push to `main` that
  changes one of them: with the same number whoever starts the new one from the web goes on with the old copy, until that
  has renewed itself. The last part goes up for a fix, the middle one for something new; `CHANGELOG.md` has a heading for
  each (a test looks for it). 1.0.0 is the first release.

## Easy to break

- The sh script has no local variables: a function that calls another must not count on a one-letter name after the call, and
  gives a result back only under a longer one (`tests/names.py` looks for it), and work on another skill begins with `new_skill`.
  In PowerShell a parameter hides a constant of the same name from everything that is called (`-Own` hid the list `$Own`),
  whatever the case of its letters; and a list that holds only the number 0 is false: ask `.Count`.
- The whole script is one block, so that half a download does nothing. In `irm | iex` it runs inside the user's own
  session: no `exit`, no `$script:` variables, no preferences changed outside the block.
- On Windows only the starters may lie in the PATH folder. Not the script: PowerShell takes a `.ps1` of the same name first,
  and the usual policy forbids it. Not the skills' folders: one of them has the program's name, and so has the starter for
  Git Bash, which finds no `.cmd` by its bare name. WSL sees that one too, through Windows's PATH, and it refuses there.
  The `.cmd` begins with `(goto)`, which ends the file before the program starts; else `uninstall` makes cmd complain that
  the batch file cannot be found.
- On Windows the question reads keys itself, and a starter's or `iex`'s own PowerShell stays above the program: it must outlive a
  Ctrl+C (`Start-Copy`), or the prompt comes back while the program still writes.
- On macOS a run started by launchd must not load its own task anew: that ends the run. It only rewrites the file.
