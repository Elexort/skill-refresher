# Architecture

One program, written twice: two scripts that do the same, one for each family of systems. A critic read both on 30 December 2026,
at `feb0b1b`, and then reworked them.

- `skill-refresher.sh`: macOS and Linux; POSIX sh, curl and the usual small tools.
- `skill-refresher.ps1`: Windows; PowerShell 5.1.
- `skills/skill-refresher/SKILL.md`: the skill that tells agents how to use the program. Never installed unasked: its description
  is read in every session of every program.
- `tests/`: `test.py`, one suite for both; `hosts.py`, the stand-in for the hosts; `paths.py`, whole chains of events on a skill's
  folder; `terminal.py`, a person at a terminal; `demo.py`, the dialogue to try by hand.

Both scripts are laid out alike: constants and folder lists, state, the hosts, the history of a SKILL.md, the search, the choice,
folders, an update, what is moved away, clones, the scheduler, commands, installing a new skill, the screen, the dialogue, the
start. The names below are those of the sh script; its twin has the same parts under Verb-Noun names.

## Where things are on the user's machine

- `~/.skill-refresher/`: the program, `skill-refresher.sh`, and the link `~/.local/bin/skill-refresher` to it. On Windows it is
  `.program\skill-refresher.ps1`, and `.bin\` has the starters: `skill-refresher.cmd` and, for Git Bash, `skill-refresher`; both
  are in `~\.local\bin` too if the terminal knows that folder, else `.bin\` is in the user's PATH.
- `~/.skill-refresher/.program/`: the program's own state; `folders`, those moved by a variable; `profile`, where our lines for
  the shell are. The folder `fresh` is there until the first skill is enabled, with a mark for each start that is going on; if none
  is, the last of them leaves nothing.
- `~/.skill-refresher/<skill>/`: `state`, called `leaving` while the skill's updates are being disabled; `SKILL.md`, the last one
  installed; `lock`; on macOS `<skill> updates`, a link to the program under the name that System Settings show.
- In a folder of skills, only while something is done there: `<skill>/.skill-refresher/`, the files to be put in place, and
  `.skill-refresher.<skill>/`, beside a folder that gives way: `new` is ours, `old` the former one.
- In the computer's folder for temporary files: `skill-refresher-<skill>-<date>-XXXXXX/`, what had to give way. The system clears
  it; until then `WHERE_ARE_MY_OLD_FILES.txt` in the skill's folder says where it is.
- One task of the scheduler for each skill.

## A run

The scheduler starts `run <skill>` at login and at noon.

1. `state` has today's date: exit, before anything else is done. Almost every start ends here.
2. `renew`: the program itself, by the steps below.
3. `learn`: the latest commit of the repository; if it is another one than last time, the last commit of the skill's folder, by a
   feed that is not counted; if that is another one too, the repository's present name and the list of the skill's files. The hash
   of that list is the version. A new one is only written down, with the time since when it has been there (`lain`).
4. `look`: which folders have this very skill; `first_look`: what a folder that is new here had before.
5. `settle`: when the version has waited, compare, download what differs, check by hash, put in place.
6. The date is written down. After a network failure it is not: two more attempts, then the next start.

## Mechanisms

**The computer**

- **The programs** (`SHARED`, `OWN`, `ALSO`): the only place where programs with skills and their folders are named; a new one is
  a line in both scripts, "folder name". People type the name without quotes, as the list shows it: nothing but letters, digits,
  blanks, dots and hyphens. `OWN` is not known to read the shared folder, so `install` offers it by its own name; `ALSO` reads it,
  so a second copy there would show twice: such a program is given the shared folder. Whoever asks for a program goes by
  `programs` (all), `places` (those `install` offers here), `match` (by the names a person writes) and `is_here`: it is on this
  computer if the folder that holds its `skills` exists, whatever lies in it. Do not look for the program itself: one that was never
  started has left nothing yet, of a deleted one the settings stay, and each has another installer on every system.
  `UNIVERSAL` is the shared folder as if it was a program.
- **Folders that a variable moves** (`MOVED`, `note_moved`, `folders`): a start by the scheduler has no variables of a shell, so
  every command that enables something writes the folders down in `.program/folders`, each with the folder of the list that it
  stands for. Whatever goes over the folders asks `folders`, not the lists.
- **State** (`load`, `save`): lines "key value" after the number of the format, 2; the comment above them says what each key
  means. A folder has one record, `dir WORD WITH FOLDER`: the word says what is still to be done with it, and with which text
  there that was agreed; whoever changes one uses `put_down`. `had` is all that is known of what the author has had. The state of
  0.5.0 (format 1) is read and turned into this one. `save` writes nothing once the skill's updates have been disabled, even if they were
  enabled anew: this is how `disable` stops a run that is going on.
- **Lock** (`lock`): one for each skill and one for the program. Nothing is locked while a run waits between attempts.
- **Refusal** (`able`): whatever a silent run needs is checked before anything is installed, because later nobody would see an
  error.
- **The program itself** (`in_place`, `make_known`, `schedule`, `settle_in`): read `docs/program.md` before any change to how it
  is put on a computer, called by its name, started from the web or by the scheduler. Raise `VERSION` in both scripts with every
  push to `main` that changes one of them, or whoever starts the new one from the web goes on with the old copy: the last part for
  a fix, the middle one for something new; `CHANGELOG.md` has a heading for each (a test looks for it). 1.0.0 is the first
  release.

**The hosts**

- **All that differs between the three** is in `api`, `raw`, `refs`, `list`, `logged`, `pushed`, `branch_born`. GitHub and GitLab
  are asked by the repository's number, Codeberg's is compared (`about`): so a renamed one goes on, and one made anew under the
  old name does not. Their address (`WEB`), which the tests replace, and our own `NAME` are one constant each.
- **Many files at once** (`many`, `codes`; `Send-Many`): the only way to ask for more than one. Half an answer counts as none:
  what broke off is deleted, and `unanswered` names whatever got neither 200 nor 404. Whoever calls it looks there. A question
  without an answer, or with 500 and more, is asked once more after two seconds, here and in `web` and nowhere else; a refusal
  (403, 429) never.
- **One moment** (`moment`, `current`): the commit and the list come from different requests, and the author may push between
  them. Whatever needs both asks here, not `refs` and `list` by itself; otherwise a version passes for as old as the commit before
  it.
- **Is there no such repository?** (`no_repository`): after too many questions GitHub says 401 to a POST of git for all of them.
  So a 401 or 404 to a POST counts only if a GET says so too, else it is a refusal, like 429.
- **Has the folder changed?** (`touch_of`, the state's `touched`): in a busy collection there is a new commit every day, and two
  counted requests a skill for each would be too many. Only the same entry of GitHub's feed as last time ends the check; anything
  else, no answer too, goes the long way. The feed is asked at the commit, not at the branch, so it cannot lag behind.
- **A list cut short** (`cut_short`): GitHub does not name all files of a very large repository. What it names is searched, the
  recorded folder is asked for by itself; a file missing from such a list does not mean that it is gone.

**The source and its versions**

- **The source of a skill** (`search`, `choose`): whoever may have it is asked at once, proved by its history, and one is taken or
  nobody, then a person chooses. Every rule there keeps a stranger's copy from winning: read `docs/choice.md` before any change.
  Installs, stars, dates of commits and links decide nothing, they can be bought or forged; and no answer is not a no. A skill has
  one source: where different ones lie under its name, all are looked for (`find_sources`), and a person says which is meant.
- **Proof** (`proved`): is this SKILL.md a version that the source ever had? Its history, then each version's hash. The quick
  question of `had_it` ("do you have this file?") only drops candidates: GitHub answers yes for forks as well.
- **Which folder of a repository is the skill's?** One ranking of all SKILL.md of a list answers it everywhere (`ranked`: the same
  file in a folder of its name, the same file, a folder of its name, any other). Of several that fit equally well the search takes
  the shorter path (`likeliest`), the dialogue asks, and `moved` takes none (`equals`).
- **A skill that has moved** (`moved`, the state's `there`): looked for in its repository, once for each new commit, by that
  ranking. "The only skill there" is never enough, and one with another text that was already there beside ours is another
  skill (`newcomers`; this is why every check moves `version_at` or `waiting_at` on). Rather "removed" than somebody else's
  skill over the user's copy. For one that is not enabled yet the list before the commit that took it away is asked for: so the
  address of an old folder works too. `path` is the folder of the installed version, `there` that of the latest one, empty for
  the root and never for "not known": until the latest is installed, unfinished copies are completed from the old folder. What
  has only been moved has the same version and does not wait.
- **Since when has a version been there?** (`lain`, `before`): by the host's own log only, day by day backwards, for a new
  version, for enabling and for the program itself alike; the state's `seen` is set back by so many days. One question for
  the whole wait would not do: a version that was withdrawn in between would pass. Nor does the log count when another branch
  has become the main one since the last look (the state's `main`): it may have had the version for long, and GitLab's log
  goes by the name of the branch. At GitHub the feed of the folder tells the days, uncounted; a merge brings in commits of any
  date, so for the earliest day the files themselves are looked at. A branch younger than the time asked for answers with its
  oldest state, so its age is asked too; Codeberg does not tell it, so there a branch that has had one state only waits.
  GitLab's log is its list of pushes (`pushed`).
- **How long to wait** (`WAIT`, `wait_ends`): the default is one constant. The wait ends three hours short of whole days: with one
  check a day, a few minutes earlier than the day before, it would end a day late.

**The skill's folders**

- **What is done to a skill's folder**: read `docs/folders.md` before any change there. Only a file that is exactly as the author
  once had it there, an empty one and our own are deleted or written over; whatever else has to go is moved away, first the note,
  then the move, then ours (`plan` says it for each file, `place` does it, `move_away` moves). A folder that gives way goes as a
  whole (`exchange`, `go_on`). What was broken off is finished (`go_on_all`), and never taken back. Whether a copy is this very
  skill: `ours`, `edited`. Clones, which git updates: `pull`, `mend`; whether one may be moved: `unsent`. No answer is not a no.
- **Enabling and installing** (`enable_one`, `install`; `name_new`, `targets`, `survey`, `enable_it`, `enabled_from`). `enable` only
  enables: it makes no new places and replaces nothing, and an address given to it says no more than which source is meant. `install`
  puts the skill where it was told to: into the programs named, all of them, or those that a person has chosen, and there whatever has the
  name gives way without another question. With another source than before (`change_source`) only what lies there goes over to it; the
  rest of the former one stays and is not updated any more. The latest version comes at once only to a skill that is not enabled yet; of
  one that is, a new folder gets what the others have, and nothing is looked at that waits.
- **How a skill is named** (`where_they_lie`, `rows_of`, `row_of`): `exa-search (Universal, Claude Code) ENABLED`, everywhere by these.
  There is one switch for a skill: enabled, it is updated wherever it lies, and the brackets name all these places. What else lies
  under its name is spoken of once: by a command in the line of `left_alone`, to a person in the question about programs. Ask
  `where_they_lie` once for a whole list, it goes over all folders; `asleep` tells whose task the scheduler will not start.
- **The question about programs** (`ask_where`, `to_choose_from`, `into_wanted`): one for the dialogue and for `install`, its list for
  agents too. `to_choose_from` lets `targets` and `survey` do all that `install` would do, and makes the rows of it: so what a row says is what
  will be. A place with something else of the name counts as an empty one with a note; for a program that reads the shared folder it names
  what gives way there too. For several skills at once nothing is replaced.
- **Is it enabled from this very source?** (`enabled_from_here`): the repository, its number and the folder; another folder there is
  another source, unless the author has moved the skill to it since the last check (`moved_here` asks the host). Whoever needs to know asks
  here, before anything follows a move by itself: else a version that waits passes for another source's, which comes at once.

**Talking to a person**

- **Who asks** (`asking`): only the dialogue, and `install` when no program is named. No other command ever does, not in a
  terminal either: agents run commands in a real one and would hang. `enable_it` itself never asks: what a person has agreed to is
  in `$T/gives` before it is called, as records of the state, and what is to be installed anew in `$T/into`. The state keeps the
  agreement with the hash of what was there until it is done: the version may have to wait. No command shown to an agent, ready to be copied,
  may replace anything that the text beside it does not name.
- **The dialogue** (`question`, `reply`, `busy`, `find_given`): read `docs/dialogue.md` before any change there. A question, the
  moving line and a pasted address have one way each. A question takes the place of the last one on the screen, so every text is of one of three
  kinds: a result (`say`) stays, a notice (`notice`) goes with the next question, the rest belongs to the question itself. Nobody else writes there.
- **The end** (`what_happened`, `tell_it`; `new_name`): whatever was asked for ends with all that has changed, and all that has not though
  it was asked for, with the reason; or it says that nothing was changed. One place makes these sentences for every command and for the
  dialogue, for one skill and for many (`closing` only sums them up), from what `enable_it` has noted: what was to be done with each
  folder (`$T/to_do`), and where files have changed (`$T/did`). Whatever a command does besides gets its sentence there. What had been
  broken off before is said too, by whatever command has finished it, a refusal included: with its own skill (`tell_moved`), or apart if it
  was another one (`done_before`, in `die`).
- **What is told** (`say`, `note`, `show`, `whole`): a paragraph is one line in the code and in a pipe. Only `show`
  breaks it, on a screen, between words, where the window ends: never break a text by hand. No other line of the scripts has more
  than 160 letters (`tests/names.py`). A command or a path goes through
  `how`, `short`, `shown` or `whole`, which mark its blanks so that it stays in one piece; in sh a text for a file or a variable
  is written by `note`, or the marks are lost. Programs are named, not folders (`programs_with`); a folder only where something was moved to.
  What the system itself says never stands alone: in ps1 `Get-Refusal` says what ended a command, `Get-Said` a reason in a sentence.
- **A command to be copied** (`how`): every text that shows one asks here. It is the one from the web while the program is
  not in its folder, or goes away when it ends because nothing is enabled yet. One that takes the place of the command just given is
  `how_again`: it keeps the `--safe-days` that was asked for.
- **Why an address is no good** (`wrong` with `kind`): a sentence for people, and beside it a code by which the program knows what
  helps: `later` (no answer), `look` (the address), `folder` (that of the skill's own folder is needed), `other`. No sentence is
  read by the program, but those of its own note (`docs/folders.md`): whoever needs to know a reason adds a code.
- **Ctrl+C** (`hold`, `release`): all that needs the network is downloaded before the skill is written down, so until then a break
  leaves nothing; from there until the files are in place, and while updates are being disabled, it is held, and what was begun
  is finished. Only git may be broken off there: a clone is whole at any moment, and `outcome` says "not finished" until the next
  start.

## Easy to break

- The sh script has no local variables: a function that calls another must not count on a one-letter name after the call, and
  gives a result back only under a longer one; one that only a single function sets is not read there before it is set, for the
  attempts of `run` are one process (`tests/names.py` looks for both). Work on another skill begins with `new_skill`. In
  PowerShell a parameter or a variable of a function hides a constant of the same name from everything that is called (`-Own` hid
  the list `$Own`), whatever the case of its letters (`tests/names.py` looks for this too); and a list that holds only the number
  0 is false: ask `.Count`.
- In the sh script 1 is "no" and 2 is "no answer" in every function; 3 and more are said in the comment above it. Under `||`, `!`
  and `if` the two are one: ask `$?` where no answer must not pass for a no.
- The sh of macOS is bash 3.2: in `$( )` a pattern of `case` needs its opening bracket, or its end passes for that of `$( )`
  (`tests/names.py` looks for this; `docs/testing.md` says how to try the script with that shell).
- A test takes the texts out of both scripts and compares them; `ONLY_SH` and `ONLY_PS` in `tests/test.py` name those that only
  one has.
- The whole script is one block, so that half a download does nothing. In `irm | iex` it runs inside the user's own session: no
  `exit`, no `$script:` variables, no preferences changed outside the block.
