# Architecture

One program, written twice: two scripts that do the same, one for each family of systems. A critic read both on 30 December 2026, at
`feb0b1b`, and then reworked them.

- `skill-refresher.sh`: macOS and Linux; POSIX sh, curl and the usual small tools.
- `skill-refresher.ps1`: Windows; PowerShell 5.1.
- `skills/skill-refresher/SKILL.md`: the skill that tells agents how to use the program. Never installed unasked: its description is read in
  every session of every program.
- `tests/`: `test.py`, one suite for both; `hosts.py`, the stand-in for the hosts; `paths.py`, whole chains of events on a skill's folder;
  `terminal.py`, a person at a terminal; `real.py`, the real hosts and the real scheduler; `names.py`, faults that can be read off the
  scripts; `demo.py`, the dialogue to try by hand; `picture.py`, README's picture; `guards/`, what measures antiviruses, by hand; `skill/`, what measures the text of our skill on models, by hand.

Both scripts are laid out alike: constants and folder lists, small helpers, state, the hosts, the history of a SKILL.md, the search, the
choice, folders, an update, what is moved away, clones, the scheduler, commands, installing a new skill, the screen, the dialogue, the
start. The names below are those of the sh script. Its twin has the same parts under Verb-Noun names, at about the same place and with
nearly the same comment: search for words of the comment.

Words: a *host* is GitHub, GitLab or Codeberg; a skill is *enabled* if this program updates it; the *shared folder* is `~/.agents/skills`;
*in hand* is the skill whose state is loaded. `$T` is the folder for the temporary files of one start, by which the functions of the sh
script hand lists to each other; `$S` is the folder of the skill in hand under `~/.skill-refresher`. In the twin `$G` holds what belongs to
the start, `$X` the skill in hand.

## Where things are on the user's machine

- `~/.skill-refresher/`: the program, `skill-refresher.sh`, and the link `~/.local/bin/skill-refresher` to it. On Windows it is
  `.program\skill-refresher.ps1`, and `.bin\` has the starters, `skill-refresher.cmd` and, for Git Bash, `skill-refresher`; both are in
  `~\.local\bin` too if the terminal knows that folder, else `.bin\` is in the user's PATH.
- `~/.skill-refresher/.program/`: the program's own state; `folders`, those moved by a variable; `proxy`, one that a shell has named; `profile`, where our lines for the shell
  are; `own_skill`, what our own skill for agents was when its updates were disabled, for `uninstall`. The folder `fresh` is there until the first skill is enabled, with a mark for each start that is going on; if none is enabled, the
  last of them leaves nothing.
- `~/.skill-refresher/<skill>/`: `state`, called `leaving` while the skill's updates are being disabled; `state.before`, an older one in case the power goes;
  `SKILL.md`, the last one installed; `lock`; `plan.NUMBER`, what is being done in one folder; on macOS `<skill> updates`, a link to the
  program under the name that System Settings show. On macOS and Linux nobody else may look into `~/.skill-refresher`.
- In a folder of skills, only while something is done there: `<skill>/.skill-refresher/NUMBER/`, the files to be put in place, and
  `.skill-refresher.<skill>/`, beside a folder that gives way as a whole. Nothing is done there only because something lies there: what is to be done
  stands in our own folder. Another computer may have the folder of skills too.
- In the computer's folder for temporary files: `skill-refresher-<skill>-<date>-XXXXXX/`, what had to give way. The system clears it; until
  then `WHERE_ARE_MY_OLD_FILES.txt` in the skill's folder says where it is.
- One task of the scheduler for each skill.

## A run

The scheduler starts `run <skill>` at login and at noon.

1. `state` has today's date: exit, before anything else is done. Almost every start ends here.
2. `renew`: the program itself, by the steps below.
3. `go_on_all`: what was broken off is finished.
4. `learn`: the latest commit of the repository; if it is another one than last time, the last commit of the skill's folder (GitHub only);
   if that is another one too, or if the wait is over, the list of the skill's files. The hash of that list is the version. A new one is
   only written down, with the time since when it has been there.
5. `look`, as the end of `learn`: which folders have this very skill. `first_look`: what a folder that is new here had before.
6. `settle`: when the version has waited, compare, download what differs, check by hash, put in place.
7. The date is written down. If a host did not answer it is not: two more attempts, then the next start.

## Mechanisms

**The computer**

- **The programs** (`SHARED`, `OWN`, `ALSO`): the only place where programs with skills and their folders are named; a new one is a line in
  both scripts, "folder name". People type the name without quotes: nothing but letters, digits, blanks, dots and hyphens. `OWN` is not
  known to read the shared folder, so `install` offers it by its own name. `ALSO` reads it, or is an older place of a program, so a second
  copy there would show twice: such a program is given the shared folder. The shared folder itself counts as a program, `UNIVERSAL`. Whoever
  asks for a program goes by `programs` (all), `places` (those `install` offers here), `match` (by the names a person writes) and `is_here`:
  it is on this computer if the folder that holds its `skills` exists. Do not look for the program itself: one that was never started has
  left nothing yet, of a deleted one the settings stay, and each has another installer on every system.
- **Folders that a variable moves** (`MOVED`, `note_moved`, `folders`): a start by the scheduler has no variables of a shell, so every
  command that can enable something writes these folders down. Whatever goes over the folders asks `folders` or `programs`, never the lists.
- **State** (`load`, `save`): lines "key value"; the comment above them says what each key means. A folder has one record, `dir WORD WITH
  FOLDER`: WORD says what is still to be done with it, WITH which version it has, or, where something gives way, the hash of what lay there
  when a person agreed to that. Whoever changes one record uses `put_down`. `save` writes nothing once the skill's updates have been
  disabled, even if they were enabled anew: this is how `disable` stops a run that is going on. Why a folder has not got the version is in `wrong`, a
  record for each (`went_wrong`, `reasons`); `error` is only that a host gave no answer. The first line is the form: when it changes, `load` reads the former ones
  too and turns them into the present one.
- **A state that is not whole** (`whole_state`, `restore`): a power cut may leave one empty or cut short. `whole_state` alone says whether it is, and
  before anybody reads it `restore` takes from `state.before` what a person has decided (source, folders, days) and what the author had before. Which version is
  there and which is the latest it forgets, and the next check asks anew, for an older state knows only an older version (it is the base only
  where the person has edited `SKILL.md` and the folder fits no other one better). `save` makes `state.before`
  from what a start has found, and at once anew when a command has changed what was decided (`decided`). If there is none either, the skill counts as not enabled
  everywhere, `status` says so, and `enable` begins anew.
- **Lock** (`lock`, `let_go`): one for each skill and one for the program. Whoever writes a state holds it, reading needs none. It names the
  computer and, on Linux, whose numbers of processes it means, for the home folder may be on several computers or in a sandbox: such a lock holds
  for an hour. Nothing is locked while a run waits between attempts. Work on a skill ends with `let_go`, which also does what a `disable` has left
  to it (`docs/folders.md`).
- **What somebody has open** (the twin only: `Invoke-Patiently`, `Move-Over`, `Read-Lines`): a reader or a scanner keeps Windows from deleting,
  moving or replacing a file or a folder, mostly for a moment; whoever does that waits by `Invoke-Patiently`. A file that another start may be
  reading, a state above all, is replaced by `Move-Over`, so that it is there at every moment, and read by `Read-Lines`, which hinders nobody.
- **What is checked first** (`able`): whatever a silent run needs is checked before anything is installed, because later nobody would see an
  error.
- **The program itself** (`bring_itself`, `in_place`, `schedule`, `renew`): how it is installed, called by its name, scheduled and renewed:
  read `docs/program.md` first. Raise `VERSION` in both scripts with every push to `main` that changes one of them, or whoever starts the
  new one from the web goes on with the old copy: the last part for a fix, the middle one for something new. A test wants a heading for the
  present version in `CHANGELOG.md`. 1.0.0 is the first release. The name is one constant, `NAME`. On Windows every
  start of its own asks for the execution policy that `$Policy` names; whoever changes the text of the task or of a starter raises `$Task` and lets `Test-Starter`
  know the former text.

**The hosts and the source of a skill**

- **Questions to a host** (`web`, `many`; `moment`, `current`): one goes by `web`, several at once by `many`, and after `many` somebody has to look at
  `unanswered`. A 200 that does not hold what was asked for is no answer (`shaped`); why an answer could not be used is noted in one place, as a
  refusal (`limit`) or a sentence (`cannot`), and told by `why_not`. Whatever is asked of git goes by `ask_git`; only the search asks many at once.
  Whatever needs the latest commit and the list of files asks `moment` or `current`, never `refs` and `list` by themselves. Where nothing comes
  directly, they go by the proxy that the person's shell names (sh only). Read `docs/hosts.md` before you change or add a question.
- **No answer is not a no**, here and in everything below: where a host or git is silent or refuses, nothing is done that only a "no" would
  allow.
- **Where a skill is now** (`find_now`; `ranked`, `moved`): which folder of a repository is the skill's is said by one ranking everywhere
  (`docs/hosts.md`).
- **How long a version waits** (`WAIT`, `lain`, `wait_ends`, `due`): counted by the host's log, for a skill and for the program itself in
  one way (`docs/hosts.md`).
- **The source of a skill** (`find_sources`, `search`, `choose`): whoever may have it is asked at once, proved by its history (`proved`: was
  this SKILL.md ever a version there?), and one is taken or nobody, then a person chooses. A skill has one source. Every rule there keeps a
  stranger's copy from winning; what can be bought or forged decides nothing: installs, stars, dates of commits, links. What an installer, gh or git
  has written down counts only if the repository of this name had the skill then, by the host's log (`held_then`). Why nobody is chosen is noted where
  it is decided (`doubt`, `other_one`, `gone_from`, `as_written`) and told by `unknown` alone, to a command and in the dialogue. Read `docs/choice.md`
  before any change.

**The skill's folders**

- **What is done to a skill's folder**: `place` puts files there, `exchange` replaces a whole folder, `pull` updates a clone. Only a file
  that is exactly as the author once had it there, an empty one and our own are deleted or written over; whatever else has to go is moved
  away (`move_away`): first the note, then the move, then ours. What was broken off is finished (`go_on_all`); only a clone's broken-off update is
  taken back by git and made anew. Whether a name may be used in a skill's folder is said by `odd_names` alone; git is called by `clone_git` alone, which
  starts nothing that the clone names. Whether a copy is this very skill: `ours`, `edited`. Read `docs/folders.md` before any change.
- **Enabling and installing** (`enable_it`): one way for all commands and the dialogue. `enable` makes no new places and replaces nothing;
  `install` puts the skill where it was told to, and what has the name there gives way. Whether a skill is enabled from this very source is
  asked by `enabled_from_here` alone. A skill that is pinned in another installer is left out where all are meant (`pinned`). Read `docs/commands.md`
  before any change.

**Talking to a person** (`docs/commands.md`; the dialogue: `docs/dialogue.md`)

- **Who asks** (`asking`): only the dialogue, and in a terminal `install` when no program is named; elsewhere it lists the programs. No
  other command ever does, not in a terminal either: agents run commands in a real one and would hang.
- **What is told** (`say`, `note`): a text for a person goes by `say`, in a question by `notice`, `remark` and `question`; nothing else
  writes to the screen, but for the one sentence at the top of the `.ps1`, for a restricted PowerShell (`docs/program.md`). A paragraph is one line in the code; never break a text by hand. A command to be copied comes from `how`, a path
  goes through `short` or `whole`, a name that a repository has given to a file, a folder or a branch through `shown`.
- **The end of a command** (`what_happened`, `tell_it`): one place makes the sentences about what has changed, what has not and why, for
  every command and for the dialogue. Whatever a command does besides gets its sentence there.
- **How a skill is named** (`rows_of`) and how it stands (`outcome`, `standing`): the same words everywhere.
- **Ctrl+C** (`hold`, `release`): whatever must not stop halfway stands between the two.

## Easy to break

- The sh script has no local variables: a function that calls another must not count on a one-letter name after the call, and gives a result
  back only under a longer one. A variable that only one function sets is set there before it is read: the attempts of `run` are one
  process, and the second would find the value of the first. `tests/names.py` looks for both.
- In PowerShell a parameter or a variable of a function hides a constant of the same name from everything that is called (`-Own` hid the
  list `$Own`), whatever the case of its letters (`tests/names.py` looks for this too); and a list that holds only the number 0 is false:
  ask `.Count`.
- In the sh script 1 is "no" and 2 is "no answer", unless the comment above the function says otherwise; 3 and more are said there. Under
  `||`, `!` and `if` the two are one: ask `$?` where no answer must not pass for a no. In the twin the comment says what stands for no
  answer, mostly `$null`: `-not` takes it for a no too, so ask `$null -eq`.
- PowerShell hands `[Array]::Sort(keys, rows)` a copy of the rows, so they stay as they were: rows are ordered by `Get-Ordered`.
- The sh of macOS is bash 3.2: in `$( )` a pattern of `case` needs its opening bracket, or its end passes for that of `$( )`
  (`tests/names.py`). `docs/testing.md` says how to try the script with that shell.
- `echo` in the sh script is ours, by `printf`: that of some shells reads `\n` and `\033` in a name.
- Behind a `|` in the sh script stands nothing that may leave before it has read all: `any_line` in place of `grep -q`, `first_line` in place of `head`. Else, where
  SIGPIPE is ignored, the shell complains on the screen (`tests/names.py`).
- Work on another skill begins with `take_up`: it also forgets what a person has agreed to for the one before.
- A test compares the texts of both scripts; `ONLY_SH` and `ONLY_PS` in `tests/test.py` name those that only one has.
- The whole script is one block, so that half a download does nothing. In `irm | iex` it runs inside the user's own session: no `exit`, no
  `$script:` variables, no preferences changed outside the block.
