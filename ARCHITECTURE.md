# Architecture

One program, written twice: two scripts that do the same, one for each family of systems.

- `skill-refresher.sh`: macOS and Linux; POSIX sh, curl and the usual small tools.
- `skill-refresher.ps1`: Windows; PowerShell 5.1.
- `skills/skill-refresher/SKILL.md`: the skill that tells agents how to use the program. Never installed unasked: its description is read in
  every session of every program.
- `tests/`: `test.py`, one suite for both; `hosts.py`, the stand-in for the hosts; `paths.py` with `paths_folders.py`, whole chains of events on a
  skill's folder; `terminal.py`, a person at a terminal; `real.py`, the real hosts and schedulers; `names.py`, faults that can be read off the
  scripts; the rest is started by hand (`docs/testing.md`).

Both scripts are laid out alike, under the same headings. The names below are those of
the sh script. Its twin has the same parts under Verb-Noun names, at about the same place and with nearly the same comment: search for words of the comment.

Words: a *host* is GitHub, GitLab or Codeberg; a skill is *enabled* if this program updates it; the *shared folder* is `~/.agents/skills`;
*in hand* is the skill whose state is loaded; a *clone* is a skill's folder that git has made. `$T` is the folder for the temporary files of one
start, by which the functions of the sh script hand lists to each other; `$S` is the folder of the skill in hand under `~/.skill-refresher`. In
the twin `$G` holds what belongs to the start, `$X` the skill in hand, `$W` the work on it; `Invoke-Aside` works on copies of the last two.

## Where things are on the user's machine

- `~/.skill-refresher/`, which on macOS and Linux nobody else may look into: the program. `~/.local/bin/skill-refresher` is a link to it. On Windows it is
  `.program\skill-refresher.ps1`, and `.bin\` has the starters, for Windows and for Git Bash; both are in `~\.local\bin` too if PATH has that folder.
- `~/.skill-refresher/.program/`: the program's own state and notes: `folders`, those moved by a variable; `proxy`, one that a shell has named, and `profile`,
  where our lines for the shell are (both sh only); `own_skill`, what our own skill was when its updates were disabled; `fresh`, there until the first skill
  is enabled, with a mark for each start that is going on: if none is enabled, the last of them leaves nothing.
- `~/.skill-refresher/<skill>/`: `state`, called `leaving` while the updates are being disabled; `state.before`, an older one in case the power goes;
  `SKILL.md`, the last one installed; `lock`; `plan.NUMBER`, what is being done in one folder; on macOS `<skill> updates`, a link to the program under
  the name that System Settings show.
- In a folder of skills, only while something is done there: `<skill>/.skill-refresher/NUMBER/`, the files to be put in place, and
  `.skill-refresher.<skill>/`, beside a folder that gives way as a whole; it stays if something in it cannot be deleted, and `status` says so. Another
  computer may have this folder too, so whether anything is to be done there stands in our own folder alone;
  what lies there only tells how far it had got.
- In the computer's folder for temporary files: `skill-refresher-<skill>-<date>-XXXXXX/`, what had to give way. The system clears it; until
  then `WHERE_ARE_MY_OLD_FILES.txt` in the skill's folder says where it is.
- One task of the scheduler for each skill.

## A run

The scheduler starts `run <skill>` at login and at noon.

1. `state` has today's date: exit, before anything else is done. Almost every start ends here.
2. `renew`: the program itself, once a day for all skills (`docs/program.md`). The new one works from the next start on.
3. If the form of the scheduler's task is a former one (`TASK`), it is made anew. `go_on_all`: what was broken off is finished.
4. `learn`: the latest commit of the repository; if it is another one than last time, at GitHub the last commit of the skill's folder;
   if that is another one too, or if the wait is over, the list of the skill's files. The hash of that list is the version. A new one is
   only written down, with the time since when it has been there.
5. `look`, as the end of `learn`: which folders have this very skill. `first_look`: what a new folder had before, and whether one that is up to date
   still is.
6. `settle`: when the version has waited, compare, download what differs, check by hash, put in place.
7. The date is written down. If a host did not answer it is not: two more attempts, then the next start. If the skill has been in no folder for a month,
   its updates are disabled.

## Mechanisms

**The computer**

- **The programs** (`SHARED`, `OWN`, `ALSO`): the only place where programs with skills and their folders are named; a new one is a line in both scripts,
  "folder name", by the comments there. Whoever asks for a program goes by `programs` (all), `places` (those `install` offers here), `match` (by
  the names a person writes) and `is_here`: it is on this computer if the folder that holds its `skills` exists. More: `docs/folders.md`.
- **Folders that a variable moves** (`MOVED`, `note_moved`, `folders`): a start by the scheduler has no variables of a shell, so every
  command that can enable something writes these folders down. Whatever goes over the folders asks `folders` or `programs`, never the lists.
- **State** (`load`, `save`): lines "key value"; the comment above them says what each key means. A folder has one record, `dir WORD WITH FOLDER`: WORD says
  what is still to be done with it. Where several words are meant, `is` and `those` ask with the lists `HOLDS`, `AGREED`, `TO_COME`, `GIVING`; single words
  stand in the code, so whoever adds one looks for all of the others there. Whoever changes one record uses `put_down`. Why a folder has not got the version
  is in `wrong`, a record for each (`went_wrong`, `reasons`); why one is left alone in `other`; `error` is only that a host gave no answer. How one that is
  not whole is restored, how the form is changed, how a state is locked: `docs/program.md`, "State and lock".
- **Lock** (`lock`, `let_go`): one for each skill and one for the program. Whoever writes a state holds it, reading needs none. Work on a skill ends with
  `let_go`, which also does what a `disable` has left to it. Nothing is locked while a run waits between attempts.
- **What somebody has open** (the twin only: `Invoke-Patiently`, `Move-Over`, `Read-Lines`): a reader or a scanner keeps Windows from deleting,
  moving or replacing a file or a folder, mostly for a moment; whoever does that waits by `Invoke-Patiently`. A file that another start may be
  reading, a state above all, is replaced by `Move-Over`, so that it is there at every moment, and read by `Read-Lines`, which hinders nobody.
- **What is checked first** (`able`): whatever a silent run needs is checked before anything is installed, because later nobody would see an
  error.
- **The program itself** (`bring_itself`, `in_place`, `schedule`, `tasks`, `renew`): how it is installed, called by its name, scheduled, renewed and
  taken off: read `docs/program.md` first. Raise `VERSION` in both scripts with every push to `main` that changes one of them, or whoever starts the
  new one from the web goes on with the old copy: the last part for a fix, the middle one for something new; 1.0.0 is the first release. A test wants a
  heading for the present version in `CHANGELOG.md`. The name is one constant, `NAME`.

**The hosts and the source of a skill**

- **Questions to a host** (`web`, `many`; `moment`, `current`): one goes by `web`, several at once by `many`, and after `many` somebody has to look at
  `unanswered`; what only git's own protocol tells by `ask_git`. An answer that does not hold what was asked for is none (`shaped`); why it could not be used
  is noted in one place, as a refusal (`limit`) or a sentence (`cannot`), and told by `why_not`. Whatever needs the latest commit and the list of files asks
  `moment` or `current`, not `refs` and `list` by themselves (only `name_new` does). Read `docs/hosts.md` before you change or add a question.
- **No answer is not a no**, here and in everything below: where a host or git is silent or refuses, nothing is done that only a "no" would
  allow.
- **Where a skill is now** (`find_now`; `ranked`, `moved`) and **how long a version waits** (`WAIT`, `lain`, `wait_ends`, `due`), for a skill and for the
  program itself: each is said in one way everywhere (`docs/hosts.md`).
- **The source of a skill** (`find_sources`, `search`, `choose`): those who may have it are asked together; only a repository that once had this SKILL.md
  (`proved`) can be taken, and one is taken or nobody, then a person chooses. A skill has one source. Every rule there keeps a stranger's copy from winning;
  what can be bought or forged decides nothing: installs, stars, dates of commits, links. What an installer has written down counts only if the repository had
  the skill then (`held_then`). Why nobody is chosen is told by `unknown`, in the dialogue by `offers`. Read `docs/choice.md` before any change.

**The skill's folders** (read `docs/folders.md` before any change)

- **What is done to a skill's folder**: `place` puts files there, `exchange` replaces a whole folder, `pull` updates a clone. Only a file that is exactly as
  the author once had it there, an empty one and our own are deleted or written over; whatever else has to go is moved away (`move_away`): first the note,
  then the move, then the author's file. What was broken off is finished (`go_on_all`); only a clone's broken-off update is taken back by git and made anew.
- **What lies in a folder** (`what_lies`; `strayed`, `has_version`, `unlike`): the folder tells, the state only says what was put there. Whoever wants to
  know asks these. Whether a copy is this very skill: `ours`, `edited`. Whether it is left alone because somebody develops it there: `lies_apart`, for a
  whole folder of skills `of_the_source`; links and `.git` are not looked at for this anywhere else.
- **Names and git**: whether a name may be used in a skill's folder is said by `odd_names` alone; the program git is called for a clone by `clone_git`
  alone, which starts nothing that the clone names (`just_git` asks what that would be, and whether an update of ours was broken off there). What holds for
  every call stands in `its_own_git`.
- **Enabling and installing** (`enable_it`): one way for all commands and the dialogue. It goes through the steps of a run from `learn` to `settle` itself, so
  a change there is one of the commands too; mostly in a subshell, out of which no variable comes back. Several at once go by `enable_picked` (who is meant by
  all: `everyone`). `enable` makes no new places and replaces nothing;
  `install` puts the skill where it was told to, and what has the name there gives way. Whether a skill is enabled from this very source is
  asked by `enabled_from_here` alone, whether another installer has pinned it by `pinned`. Read `docs/commands.md` before any change.

**Talking to a person** (`docs/commands.md`; the dialogue: `docs/dialogue.md`)

- **Who asks** (`asking`): only the dialogue, and in a terminal `install` when no program is named; elsewhere it lists the programs. No
  other command ever does, not in a terminal either: agents run commands in a real one and would hang.
- **What is told** (`say`, `note`): a text for a person goes by `say`, in a question by `notice`, `remark` and `question`; nothing else writes to the screen,
  but for one sentence at the top of the `.ps1`. A paragraph is one line in the code; never break a text by hand. A command to be copied comes from `how`, a
  path goes through `short` or `whole`, a name that a repository has given to a file, a folder or a branch through `shown`.
- **The end of a command** (`what_happened`, `tell_it`, `ending`): one place makes the sentences about what has changed, what has not and why, for
  `enable`, `install` and the dialogue, and whatever these do besides gets its sentence there. `disable`, `uninstall` and `status` have their own.
- **How a skill is named** (`rows_of`) and how it stands (`outcome`, `standing`): the same words everywhere.
- **Ctrl+C** (`hold`, `release`): whatever must not stop halfway stands between the two.

## Easy to break

What `tests/names.py` finds by itself is marked (n).

- (n) The sh script has no local variables: a function that calls another must not count on a one-letter name after the call, and gives a result back only under
  a longer one. A variable that only one function sets is set there before it is read: the attempts of `run` are one process, and the second would find the
  value of the first. `load` makes every key of the state a variable: a new key must not have the name of another one (not found by itself).
- (n) In PowerShell a parameter or a variable of a function hides a constant of the same name, whatever its case, from everything that is called (`-Own` hid the
  list `$Own`, `$w` the table `$W`); and `-and` binds no more than `-or`: between them stand brackets.
- In PowerShell a list that holds only the number 0 is false: ask `.Count`; and `[Array]::Sort(keys, rows)` sorts a copy of the rows: order them by
  `Get-Ordered`.
- In the sh script 1 is "no" and 2 is "no answer", unless the comment above the function says otherwise; 3 and more are said there. Under `||`, `!` and `if`
  the two are one: ask `$?` where no answer must not pass for a no. In the twin the comment says what stands for no answer, mostly `$null`: `-not` takes it
  for a no too, so ask `$null -eq`.
- (n) The sh of macOS is bash 3.2: in `$( )` a pattern of `case` needs its opening bracket, or its end passes for that of `$( )`. `docs/testing.md` says how to
  try the script with that shell.
- `echo` in the sh script is ours, by `printf`: that of some shells reads `\n` and `\033` in a name.
- (n) Behind a `|` in the sh script stands nothing that may leave before it has read all: `any_line` in place of `grep -q`, `first_line` in place of `head`.
  Else, where SIGPIPE is ignored, the shell complains on the screen.
- Work on another skill begins with `take_up`: it also forgets what a person has agreed to for the one before.
- A test compares the texts of both scripts; `ONLY_SH` and `ONLY_PS` in `tests/test.py` name those that only one has.
- The whole script is one block, so that half a download does nothing. In `irm | iex` it runs inside the user's own session: no `exit`, no
  `$script:` variables, no preferences changed outside the block. Its top has to work in a restricted PowerShell too: `docs/program.md`.
- (n) A line of code has at most 160 letters; a text for a person stays one line.
