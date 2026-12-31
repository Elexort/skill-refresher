# One question about programs, `enable` and `disable`, programs by their folders

The developer tried the dialogue of 0.6.0 on 31 December and could not tell in which programs their skill was kept up to date. Their
words: `../menu/developer.md`, the twenty-sixth and the twenty-seventh answer; read both first, they come before anything here that
contradicts them. This is what was agreed, made precise by the lead. It is the last work before they look at the dialogue again and
0.6 goes into `main`.

You are in charge of the whole of it: both scripts, tests, demo, documents, a review by an agent of your own model, one report.

## 1. Two words for one state

- The commands are `enable <skill>`, `enable --all`, `disable <skill>`, `disable --all`. `add` and `remove` are gone, without an
  alias: nobody has them. `install`, `status`, `uninstall`, `--safe-days`, `--all` stay.
- A skill's automatic updates are **enabled** or **disabled**, and the program **enables** or **disables** them. Whatever a person or an
  agent reads says it so and in no other way: screens, answers, `--help`, the skill for agents, `CHANGELOG.md` where it speaks of this
  version, `docs/`, `ARCHITECTURE.md`. "Turn on", "turn off", "is on", "is off", "kept up to date" as names of this state disappear.
  Where a skill comes from: "updated from GitHub: exa-labs/agent-skills".
- The task in the system's scheduler is another thing: it is "disabled in the system's scheduler, or gone".
- Functions and comments follow where one thing would otherwise have two names. `enable` is also a builtin of bash: give the function
  another name. The words inside a state (`ok`, `new`, `all`, `add`, `yes`, `in`, `out`, `leaving`) stay, the format stays 2: the
  developer's computer has such a state.
- A check in the tests that the old words do not come back into the texts of the scripts, README and the skill for agents.

## 2. A program counts by its folder, and what is shown is what is updated

Whether the program itself is there cannot be told for certain without code for each of them: one that has never been started has left
nothing yet, of a deleted one the settings stay, and its installer is another on every system (`npx skills` asks for the folder too, and
has code of its own for a few). By the developer's rule the program therefore does not look for it any more.

- A program is on this computer if the folder that holds its `skills` exists, whatever lies in it. `is_here` says just that. The
  question, the list for agents, `--all` and the example of a command all go by it, so a folder that some installer has left counts too
  (`~/.openclaw` on the developer's computer).
- Wherever programs are named for a skill, every program is named in whose folder it lies: the same folders that are updated. Nothing is
  updated without being named, and nothing is named as enabled that is not updated.
- The words must stay true. Not "found on this computer" where only a folder was found: for example "These programs have a folder on
  this computer:", "Kode has no folder on this computer yet. The skill is there for it all the same, in …".
- Write the reason into `ARCHITECTURE.md`, "The programs", in a sentence, or somebody will build the detection again.

## 3. One row for a skill, everywhere

`exa-search (Universal, Claude Code, Antigravity) ENABLED`, the last word green. One function makes it, for the list of skills, the head of
a skill's own screen, the lines of many, the end, `enable`, `enable --all`, `install`, `status`.

- Not enabled: the name and the programs, no word.
- `ENABLED` belongs to the skill, not to a program: every copy of an enabled skill is updated. The brackets of an enabled skill name the
  programs in whose folder it is updated, and the row says nothing more: `exa-search (Universal, Claude Code) ENABLED`, also if LM Studio has
  another skill of this name. There is no word `installed` and no second colour.
- A copy that no check has seen yet is named among the others if its `SKILL.md` is the same as that of a copy which is updated: somebody has
  copied the folder, and the next check takes it in. No host is asked for that. Any other is not named until the check has looked at it.
- **What lies under the name and is not this skill is spoken of once in each mode**: in the dialogue only in the rows of the question about
  programs (section 4), not at the end and not on the skill's own screen; in the answer of `enable`, `enable --all`, `install` with programs named, and in
  `status` in the one line "Left alone: …". What cannot be chosen there, such as a git folder with changes that are not pushed, is said on the
  skill's own screen too, for there nobody would learn of it otherwise.
- An enabled skill of which no copy can be updated: what `outcome` says of it, in place of `ENABLED`.
- Its task is disabled in the scheduler or gone: no ENABLED but those words, and in the dialogue the first row of its menu enables it
  again, without a command to be typed. Ask the scheduler once for all skills if it can be asked so (the twin's `Test-Off` nearly does).
- More than ten programs: the list of the dialogue names the first nine and "and 36 more", every other place names all. Some
  installers fill the folders of all programs they know, over forty.
- Walk each folder once for the whole list, not once for each skill: with fifty skills it must not become slower to look at.
- `NO_COLOR` as today. The words alone must be enough where there is no colour.

The source leaves the list; the skill's own screen and `status` have it.

## 4. The question about programs

Agreed anew with the developer on 31 December, about 15:20 (the twenty-eighth and the twenty-ninth answer); this stands in place of what was
here before. It is the same step in the same places. What has changed: its text says that installing enables, the programs that have the
skill are named in it and are not rows, and what lies there under the skill's name but is not it can be chosen.

One function in each script asks it, for the dialogue and for `install`; copy `ask_days`, not a new way of asking.

```
Updates of exa-search will be enabled where it is installed: Universal, Claude Code.
Where else to install it and enable updates?
  -1) Back (or Esc)
   1) OpenClaw
   2) Antigravity
   3) LM Studio      will replace another skill of this name
   4) Choose all
   5) Nowhere else
Type the number of each program to install it into.
```

- **There is one switch for a skill, not one for each program.** Enabled, it is updated wherever it lies, and a copy that turns up later is
  found and updated. So nobody is asked where to enable, and whatever is installed by this question is enabled.
- **The first line** names every program that has a copy which will be updated, those that read the shared folder and have one of their own
  too. For an enabled skill: "Updates of exa-search are enabled where it is installed: …". What is never touched, such as a git folder with
  changes that are not pushed, is named in a line of its own with the reason, in the words of `left_alone`.
- **Every row can be chosen.** Nothing of the name lies there: the name alone (`Universal` with its explanation, as today). Another skill of the
  name, or a copy whose `SKILL.md` somebody has changed, or only a link: such a place counts as an empty one, on the same terms as the others,
  and its row says in a few words what is lost: "will replace another skill of this name", "will replace a copy changed by hand", "will replace
  a link to another folder". Choosing it is the person's yes; what happens then is what `install` does there with an address, by the same code,
  note in the skill's folder included. Not chosen, it stays, and nothing is said of it at the end: the person has just seen the row. A program
  that reads the shared folder has a row only if such a thing lies in its own folder.
- **No copy at all is from the chosen source** (its address was pasted, or a source was chosen that is only similar): the same, all of these places are
  empty ones. So the question is "Where to install pdf and enable updates?", as for a skill that lies nowhere, each such place with its note.
  Nothing is replaced where the person has not chosen the row. With that the question of `agree` and the sentence "Your copy is not from
  there, it will be replaced" are gone from the dialogue, and `by_address` with them. The commands stay as they are: `enable <address>` asks
  nothing, the address is the truth, and what lies under the name gives way everywhere.
- "Choose all" means all rows. "Nowhere else": an empty Enter does nothing (the developer's rule), so "no more" needs a row; typed together with
  programs it only means "no others".
- **A skill that lies nowhere yet** (only in `install`): "Where to install exa-search and enable updates?", without the first line and without
  "Nowhere else".
- **Several skills**: "Updates will be enabled wherever these skills are installed." ("are enabled", if all of them are) and "Where else to install
  them and enable updates?", once for all of them; they have been named just before. A row says how many of them the program has: "has 1 of
  2". One that has all of them has no row. Into each program chosen goes what is not there yet. The sources are not known at this moment, so
  nothing is replaced here. If a chosen program did not get one of the skills because another skill of the name lies there, the end says so
  in one line, with how to replace it: choose that skill alone. Of a program that was not chosen nothing is said.
- No question if there is no row: it goes on, and the end names the programs.
- `install` shows the same command without questions below it, as today; the dialogue does not.
- `install <address>` without programs where nobody can answer names the programs by the same function, so with the same notes. The programs in its
  example, and in the ready command that `enable` gives, are never ones with a note: an agent copies the command as it is.

Where it comes:

| | |
|---|---|
| a skill that is not enabled is chosen | after its source, before the days |
| several, or all, with one among them that is not enabled | after "Enable automatic updates" where that is asked, before the days, before the long search |
| a skill that is enabled | new first row of its menu, "Install into other programs", only if the question would have a row; no days |
| several that are all enabled | the same row in their menu |
| `install <address>` in a terminal, no programs named | as today, with the new text; if it would have no row, it goes on as `enable` would with this source, without replacing anything |
| the program's own skill at the end | no question, into all, as today |

"Back" leads to the question before, everywhere.

What a program that was chosen gets: the author's files, never a copy of the person's folder. If the skill was not enabled, the present
version at once, and in the folders that had it as well, as with `install`: or else the new folder would stay empty until the wait is over.
"Nowhere else": as `enable` today, a version that is too young waits. If it was enabled, the new folder gets what the others have.

At the end the answer names the programs: "Done. Automatic updates are enabled: exa-search (Universal, Claude Code, Antigravity)."

### Different skills under one name: which one is meant

Agreed with the developer on 31 December, about 16:00. Once a source is chosen, whatever lies elsewhere under the name and is not from there
counts as not installed there: sections 3 and 4 as they stand.

- **The source of every different copy is looked for**, not only of the first one: in the order of `folders`, for each `SKILL.md` that is not a
  version of a source found already. Tried with made-up skills: today a copy changed by hand in Universal hides the author's own in Claude
  Code ("not found where it is from"), and of two authors' skills the dialogue offers only the first, as if there were no other.
- All copies of one source, or only one of them has a source: nobody is asked, as today. What has no source cannot be updated anyway.
- **Two sources or more: only one can be updated, and a person says which.** In the dialogue the question about the source has them all as rows,
  each beginning with the programs in which its copy lies ("in Universal, 90,000 installs, …"), and a line above says why there is a choice:
  "These are different skills under one name, and only one of them can be updated." With several skills at once such a one is asked about at the
  end, like those whose source is not certain today.
- `enable <skill>` refuses then, in the way of `unknown`: nothing was changed; for each source the programs that have it and the ready command
  `enable <address>`. `enable --all` leaves this skill out with the same words and goes on with the rest. A skill that is enabled has its
  source: no refusal, its other copies are just left alone.
- No answer about one of the copies is not a no: as with the first copy today.
- `install <address>` with the question, for a skill that is updated from another source: the first line says "are enabled" of what is not
  enabled yet. It must say "will be", and in a few words that the updates from the former source end with it.

### What the commands do with an address

Agreed on 31 December, about 16:10. **`enable` only turns on and replaces nothing; `install` replaces, and only where it was told to**: in the
programs named, with `--all` in all, without either nowhere (it asks, or names the programs). This takes back "the address is the truth" for
`enable`; for `install` it stays.

- `enable <address>`: the address only says which source is meant. Which copies are from there is found out as with a name, so an edited
  `SKILL.md` stays too. They are enabled, everything else under the name is left alone, in the one line.
- No copy is from there: it refuses, nothing was changed, and gives the ready command `install <address> <the programs that have something of the
  name>`. Nothing of the name lies anywhere: as today.
- **The skill is updated from another source so far.** From then on it is updated from the new one. Of the former one's copies only those
  in the programs named give way (by the list of files, as today); the others stay and are not updated any more, and the answer says so in a line. Today
  `install <address> Claude Code` puts the new skill into every program that had the former one; in the question it is right already (`by_row`).
- The command that takes it back must do so: `install <former address> <the programs where it gave way>`, or `enable <former address>` if nothing did.
- What served only the replacing by `enable` leaves the code, and its scenarios change with it, instead of new ones beside them. The chains (`sources`,
  `lies`) have the old rule in what they expect.
- `skills/skill-refresher/SKILL.md`: the warning that `enable` with a wrong address puts a stranger's skill in place of the user's is not true
  any more; what it says of `install` stays. If the answer of `enable` names several skills, the agent shows them to the user with the programs where
  they lie, and lets them choose.
- `docs/folders.md`, `docs/choice.md` and "Installing" in `ARCHITECTURE.md` say the old rule in several places. README is done.

## 5. `enable` tells where the skill is, and where it is not

It asks nothing, puts the skill nowhere new, and answers so (the wording is yours):

```
exa-search (Universal, Claude Code) ENABLED
Enabled just now, from GitHub: exa-labs/agent-skills. Both copies were brought to the latest version.
These have a folder here, but not this skill: Antigravity, LM Studio. If it is wanted there too: skill-refresher install https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search Antigravity LM Studio
A copy that somebody puts into another program's folder is found at the next daily check and updated from then on.
```

It must read as a choice, not as something still to be done: agents do what an answer seems to ask for. `enable --all` says the last two
things once at the end, without the ready command. The skill for agents says both too.

### The end says outright what happened

The developer, 31 December, about 16:15, of every case: «в конце текст должен проговаривать что произошло явно, это в принципе правило для
любого случая». As a rule: whatever a person or an agent has the program do, by a command or in the interactive mode, ends with a plain answer:
all that has changed, and all that was asked for but has not, with the reason. (So a program whose row was not chosen is not named at the end: it
was not asked for and has not changed.) The lead went through the ends with made-up skills (a snapshot of 16:13). Where it does not hold:

| | what is said today | what is missing |
|---|---|---|
| `enable pdf` three times: the first brings an old version to the latest, the second changes nothing, the third has `--safe-days 5` | the same answer, word for word | enabled now or before; what this command has updated; that nothing changed; the new wait (the dialogue says it) |
| `install <address> --all`, twice | "Done. pdf is installed: Universal, Claude Code, LM Studio." both times | into which it was put (LM Studio), where it was updated; that nothing changed the second time |
| the dialogue, LM Studio chosen | "Done. Automatic updates are enabled: pdf (Universal, Claude Code, LM Studio). The latest version is installed." | that it was put into LM Studio |
| another skill gave way | "Moved out of ~/.claude/skills/pdf: all that was there, another skill of this name …" | that it was replaced in Claude Code |
| the source changed | the way back | where the former one stays and is not updated any more |
| the first skill is enabled: the program stays on the computer, and its name is made known (`in_place`, `make_known`) | "In a new terminal window this program is called by its name: skill-refresher" | that the program is installed now, in which folder, and what was changed for its name: lines in `~/.zprofile` or `~/.bashrc` (which file), or the PATH variable |
| `uninstall` | "The program is gone. The skills stay where they are." | that its tasks and its name in the terminal have gone with it |

So each end is made of what has happened, a short sentence for each, and only of what has:

- the updates were enabled now, or had been before;
- installed into: the programs that did not have it;
- updated to the latest version: the programs whose files have changed; or it was the latest already;
- replaced in: the program, what was there, and where that lies now;
- not updated any more: where the former source's copies stay;
- the wait, if it has changed: now, and until now; a new version that waits, until when;
- what was asked for and has not happened, with the reason;
- or that nothing was changed.

Programs are named, not folders; a folder only where something was moved to. One function makes it for the commands and for the dialogue, for one skill
and for many (`closing` with what it calls), or the words drift apart. The runs of the scheduler stay silent; what they did is in `status`. A
scenario goes through the ends: two commands that did different things may not give the same answer.

## 6. Nothing new asks an agent

Only the start without a command, and `install <address>` without programs, both in a terminal, ask anything; the rest never does, in a
terminal neither. A test runs every other command in each of its forms in a real terminal without typing anything, and each must end by
itself; and the two that ask end by themselves without a terminal.

## 7. The number is 0.7.0

In both scripts, and as the heading of `CHANGELOG.md` (the developer's word of 31 December, about 16:30; 0.6.0 was never out). The developer has installed 0.6.0 from this checkout: with
the same number a start from here would go on with that old copy (`docs/program.md`, "The start").

## Who writes what

- `README.md` and `../readme-draft-ru.md` are the lead's: they are being changed to the new commands while you begin, and are in the
  checkout before you need them. Tell the lead in the report what in them is not true.
- All else is yours, `ARCHITECTURE.md`, `docs/`, `CHANGELOG.md`, the skill for agents and `tests/demo.py` included. The demo's made-up
  home has to show all of it: a program without the skill, one that some installer has only left a folder of, a copy that is not updated,
  an enabled skill that can still go somewhere.
- `STATE.md`, `ROADMAP.md`, `CLAUDE.md` are the lead's.

## Tricky places

- **The developer's own installation.** Since 14:09 the program is installed on this computer: `~/.skill-refresher`, the task
  `skill-refresher.exa-search.<user>`. It is theirs: never start the program with the real home folder, and never run `--real` or
  `--only-real` on Windows here, they use both. In WSL they may.
- `survey` begins `gives` anew, and `agree` has written into it what the person has agreed to replace. Both must come through.
- The rows must be right at the moment they are shown: what a row calls "another skill" is what will be moved away, and what the first line
  names is what will be updated. If something else lies there by the time it is done, the state's records catch it, as with `install`.
- `fresh` in `turn_on` is refused today to everything but `install` once a copy from the source is there; a program chosen in the dialogue
  needs it, "Nowhere else" and `enable` must not get it. An enabled skill never gets it.
- Enabled, every copy a clone, its first version still waiting, and then another program is chosen: what does it get, and what is said?
- An edited copy, a link, a clone, a folder without `SKILL.md`, a folder that cannot be written to in a program that is chosen; one that is
  chosen while its folder leads into a git checkout. What `install` does there today is right for the dialogue as well.
- Ctrl+C and "back" in the new question, and in the search after it, leave nothing.
- `Universal` chosen while a program that reads it has a copy of its own: `copies_beside` knows what to do.
- One of the names of a program may stand for two folders (Hermes, OpenClaw, Antigravity): one row.
- 160 letters a line, ASCII in the ps1, no local variables in the sh, the traps of PowerShell: `ARCHITECTURE.md`, "Easy to break".

## Checks

While you work only the scenarios concerned. New ones for: each row of the table above, for one skill and for several; the words and the
colour of a row in each of its states; what a chosen program gets, enabled or not, while a version waits; back from every question;
over ten programs; the scheduler's task disabled; the folder that an installer has left. The chains `several`, `sources` and `lies`, and a hundred at random with a new seed. Then the reviewer, with this brief and the
change alone. Their findings mended, then the whole suite once: Windows (`--together 4`), WSL, WSL with bash 3.2.
The computer is the developer's, they work at it: no windows, one suite at a time.

Commit on `dialogue` by name as you go, with `[skip ci]`; the lead pushes. Your `state.md` lies beside this file.

## Report

By the common rules, in a file `report.md` here, and in it word for word what `tests/demo.py --answers` prints for: the list; the question for one skill and for several; the menu of an enabled skill; the end; `status`; `enable` without a terminal.
The lead shows these to the developer. Ask before you start on something that contradicts the developer's words, changes the format of the state, or makes a command ask that does not today.
