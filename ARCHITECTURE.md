# Architecture

One program, written twice: two scripts that do the same, one for each family of systems. A critic read both on 30 December 2026, at `feb0b1b`; what follows from it is in `ROADMAP.md`, `less-code`.

- `skill-refresher.sh`: macOS and Linux; POSIX sh, curl and the usual small tools.
- `skill-refresher.ps1`: Windows; PowerShell 5.1.
- `skills/skill-refresher/SKILL.md`: the skill that tells agents how to use the program. Never installed unasked: its description is read in every session of every program.
- `tests/`: one suite for both; `paths.py`, whole chains of events on a skill's folder; `terminal.py`, a person at a terminal; `demo.py`, the
  dialogue to try by hand.

Both scripts are laid out alike: constants and folder lists, state, the hosts, the history of a SKILL.md, the search, the
choice, folders, an update, the scheduler, commands, installing a new skill, the screen, the dialogue, the start. The names below are those of the sh script; its twin has the
same parts under Verb-Noun names.

## Where things are on the user's machine

- `~/.skill-refresher/`: the program, `skill-refresher.sh`, and the link `~/.local/bin/skill-refresher` to it. On Windows it
  is `.program\skill-refresher.ps1`, and `.bin\` has the starters: `skill-refresher.cmd` and, for Git Bash, `skill-refresher`; both are in
  `~\.local\bin` too if the terminal knows that folder, else `.bin\` is in the user's PATH.
- `~/.skill-refresher/.program/`: the program's own state; `folders`, those moved by a variable; `profile`, where our lines for the shell are. The folder `fresh` is there until the first skill is on, with a
  mark for each start that is going on; if none is turned on, the last of them leaves nothing.
- `~/.skill-refresher/<skill>/`: `state`, called `leaving` while the skill is being turned off; `SKILL.md`, the last one installed; `lock`; on macOS `<skill> updates`, a link to
  the program under the name that System Settings show.
- In a folder of skills, only while something is done there: `<skill>/.skill-refresher/`, the files to be put in place, and `.skill-refresher.<skill>`,
  another skill that gives way.
- One task of the scheduler for each skill.

## A run

The scheduler starts `run <skill>` at login and at noon.

1. `state` has today's date: exit, before anything else is done. Almost every start ends here.
2. `renew`: the program itself, by the steps below.
3. `learn`: the latest commit of the repository; if it is another one than last time, the last commit of the skill's folder, by a
   feed that is not counted; if that is another one too, the repository's present name and the list of the skill's files. The hash of that list is the version. A new one is only written down, with the host's time.
4. `look`: which folders have this very skill; `first_look`: what a folder that is new here had before.
5. `settle`: when the version has waited, compare, download what differs, check by hash, put in place.
6. The date is written down. After a network failure it is not: two more attempts, then the next start.

## Mechanisms

- **The programs** (`SHARED`, `OWN`, `ALSO`): the only place where programs with skills and their folders are named; a new one is a line in
  both scripts, "folder name". People type the name without quotes, as the list shows it: nothing but letters, digits, blanks, dots and hyphens. `OWN` is not known to read the shared folder, so `install` offers it by its own name; `ALSO` reads it,
  so a second copy there would show twice: such a program is given the shared folder. Whoever asks for a program goes by `programs`
  (all), `places` (those `install` offers here), `match` (by the names a person writes) and `is_here`: a program is on this computer if
  something besides skills lies in its folder, because installers of skills make the folders of programs that are not. `UNIVERSAL` is the
  shared folder as if it was a program.
- **Folders that a variable moves** (`MOVED`, `note_moved`, `folders`; `Save-Moved`, `Get-Folders`): a start by the scheduler has no
  variables of a shell, so every command that turns something on writes the folders down in `.program/folders`, each with the folder of the list that it stands for. Whatever goes over the
  folders asks `folders`, not the lists.
- **The name** (`NAME`) and **the hosts' address** (`WEB`) are one constant each. The tests replace `WEB`.
- **Called by its name** (`in_place`, `make_known`, `take_out`; `Set-InPlace`, `Write-Starters`): set up once, when the first skill is turned on, so
  that whoever takes it out does not get it back. If PATH has `~/.local/bin`, the link there is all; else a marked block goes to the end of the file
  that the person's shell reads, on Windows a folder into the user's PATH. At the end, so that no tool of theirs is hidden by it. It is their
  file: `uninstall` takes out exactly our lines.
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
  `$T/agreed` (`$G.Agreed`) before it is called, what is to be installed anew in `$T/into`, what gives way in `$T/gives`. The state keeps the
  agreement (`yes`, `way`, with the hash of what was there) until it is done: the version may have to wait.
- **A question** (`question`, `row`, `under`, `reply`; `New-Question`, `Add-Row`, `$G.Ask`, `Read-Reply`): the only way to ask. It
  numbers the rows, reads one number, several, days or an address, repeats itself after a wrong answer and gives back "back" for -1,
  Esc and the end of the input; `help` names the function that explains the question. Each screen is a loop of its own in which
  "back" returns 1 to the one before it. Something new to ask copies `ask_days`, the simplest.
- **The screen** (`busy`, `calm`, `tell`; `Show-Busy`, `Hide-Busy`, `Write-Out`): `busy` says what is being done on a line that moves, and
  does nothing where nobody asks. Whatever is written meanwhile goes through `tell`, or it lands in that line. Whatever may take more
  than a second sets its own `busy`. `leave` gives the terminal back as it was.
- **What is told** (`say`, `note`, `show`, `whole`, `closing`; `Write-Out`, `Get-Broken`, `Get-Unbroken`, `Get-Closing`): a paragraph is one line in the code
  and in a pipe. Only `show` breaks it, on a screen, between words, where the window ends: never break a text by hand. A command or a path
  goes through `how`, `short`, `shown` or `whole`, which mark its blanks so that it stays in one piece; in sh a text for a file or a variable
  is written by `note`, or the marks are lost. How it went is said by `closing`, in the same words for one skill and for many.
- **Installing** (`install`, `add` with an address; `name_new`, `targets`, `survey`, `turn_on`, `on_from`): one way for both, but `add` makes no new places. The
  address is the truth: another skill of the name gives way without a question, one that is kept up to date from elsewhere too (`change_source`),
  and the answer says what was there and how to take it back. Without an address another skill is never replaced. The latest version comes at once only to a
  skill that is not on yet; of one that is, a new folder gets what the others have, and nothing is looked at that waits.
- **Ctrl+C** (`hold`, `release`; `Suspend-Break`, `Resume-Break`): all that needs the network is downloaded before the skill is written
  down, so until then a break leaves nothing; from there until the files are in place, and while a skill is being turned off, it is held:
  what was begun is finished, the dialogue says how it went and leaves (`note_break`, `heed_break`; `Assert-NotBroken`). Only git may be broken off there: a
  clone is whole at any moment, and `outcome` says "not finished" until the next start.
- **An address that a person pastes** (`find_given`): only the skill in hand is looked for there, by its text, then by its name; it counts like that of a
  command. If the program itself proposes a source, `judge` says which copies are not from there, and only a person may have them replaced (`agree`).
- **A command to be copied** (`how`): every text that shows one asks here. While nothing is on yet it is the one from the web: the
  program goes away when it ends.
- **How old is it** (`before`, `old_enough`): by the host's own log only. It answers with the oldest state for a repository
  or a branch younger than the time asked for, so the age of both is checked too. GitLab's log is its list of pushes (`pushed`).
- **How long to wait** (`WAIT`, `wait_ends`): the default is one constant. The wait ends three hours short of whole days: with
  one check a day, a few minutes earlier than the day before, it would end a day late.
- **The source of a skill** (`search`, `choose`; `Select-Proved`): whoever may have it is asked at once, proved by its history, and one is taken or
  nobody, then a person chooses. Every rule there keeps a stranger's copy from winning: read `docs/choice.md` before any change.
  Installs, stars, dates of commits and links decide nothing, they can be bought or forged; and no answer is not a no.
- **Proof** (`proved`): is this SKILL.md a version that the source ever had? Its history, then each version's hash. The quick question of
  `had_it` ("do you have this file?") only drops candidates: GitHub answers yes for forks as well.
- **A list cut short** (`cut_short`): GitHub does not name all files of a very large repository. What it names is searched, the
  recorded folder is asked for by itself; a file missing from such a list does not mean that it is gone.
- **What is done to a skill's folder**: read `docs/folders.md` before any change there. Whether a copy is this very skill (`ours`, `edited`); what in it is the
  person's, told by what the folder had before, its base (`based`, `what_it_has`), and what is done with each file (`plan`, nowhere else); what gives
  way to an address (`survey`, `gives_way`, `swap`); how what was broken off comes to its end (`finish`, `put_back`); clones, which git updates (`pull`,
  `unpushed`, `unpublished`). The version and the bases are in the state before the first file is replaced; files are prepared in the working folder
  and moved one by one, SKILL.md last. No copy of what gives way is kept, so it must be certain; and no answer is not a no.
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
  gives a result back only under a longer one; one that only a single function sets is not read there before it is set, for the attempts of `run` are one process (`tests/names.py` looks for both). Work on another skill begins with `new_skill`.
  In PowerShell a parameter or a variable of a function hides a constant of the same name from everything that is called (`-Own` hid the
  list `$Own`), whatever the case of its letters (`tests/names.py` looks for this too); and a list that holds only the number 0 is false: ask `.Count`.
- In the sh script "no answer" is 1 in some functions and 2 in others: read the comment of a function before you call it, for no answer must never pass for a no.
- Some texts are read by the program itself: `no SKILL.md`, `NOT_AS`, what `set_source` looks for in `$wrong`. Whoever improves a sentence searches both scripts for it first.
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
