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
- Enabled, but a copy is not updated (another skill of the name, changed by hand, a link to where it is developed, not pushed, not seen
  yet): `exa-search (Universal, Claude Code) ENABLED, (LM Studio) installed`, `installed` in blue. Why it is not updated is said where
  it is said today, on the skill's screen and in `status`.
- Its task is disabled in the scheduler or gone: no ENABLED but those words, and in the dialogue the first row of its menu enables it
  again, without a command to be typed. Ask the scheduler once for all skills if it can be asked so (the twin's `Test-Off` nearly does).
- More than ten programs: the list of the dialogue names the first nine and "and 36 more", every other place names all. Some
  installers fill the folders of all programs they know, over forty.
- Walk each folder once for the whole list, not once for each skill: with fifty skills it must not become slower to look at.
- Blue is the bright one (94, `Blue` of the console): the plain 34 cannot be read on black. `NO_COLOR` as today. The words alone must be
  enough where there is no colour.

The source leaves the list; the skill's own screen and `status` have it.

## 4. The question about programs

One function in each script asks it, for the dialogue and for `install`; copy `ask_days`, not a new way of asking.

```
Where else to install exa-search?
  -1) Back (or Esc)
      Universal      installed    the folder ~/.agents/skills: Codex, Cline and dozens of other programs read it
      Claude Code    installed
   1) OpenClaw
   2) Antigravity
   3) LM Studio
   4) Choose all
   5) Nowhere else
Type the number of each program to install it into.
```

- Without a number, first, stand the programs that have it: `installed` in blue if this copy is not enabled now, `ENABLED` in green if it
  is. There is nothing to choose there, and nobody must think that what is not chosen is taken away. A program that reads the shared
  folder and has a copy of its own is named here too, by its name.
- Then the rest with numbers, in the order of today, "Choose all", and "Nowhere else": an empty Enter does nothing (the developer's
  rule), so "no more" needs a row. Typed together with programs, it only means "no others". A skill that lies nowhere yet is asked "Where
  to install …?", without that row.
- Another skill of the name, or one changed by hand, that is to stay: no number, and the row says so. In `install <address>` it gives way
  as today, so there it has a number, and the row says that it will be moved away.
- Several skills: "Where else to install these skills?" (they have been named just before), once for all of them. `installed` or `ENABLED`
  where all of them are, else a number and "installed: 1 of 2". Into each program chosen goes what is not there yet; whatever lies there
  under a skill's name stays as `enable` would leave it.
- No question if there is nothing to choose.
- `install` shows the same command without questions below it, as today; the dialogue does not.

Where it comes:

| | |
|---|---|
| a skill that is not enabled is chosen | after its source, before the days |
| several, or all, with one among them that is not enabled | after "Enable automatic updates" where that is asked, before the days, before the long search |
| a skill that is enabled | new first row of its menu, "Install into other programs", only if there is one without it; no days |
| several that are all enabled | the same row in their menu |
| `install <address>` in a terminal, no programs named | as today, the new look; if every folder has it, no question: it goes on as `enable` would with this source, without replacing anything |
| the program's own skill at the end | no question, into all, as today |

"Back" leads to the question before, everywhere.

What a program that was chosen gets: the author's files, never a copy of the person's folder. If the skill was not enabled, the present
version at once, and in the folders that had it as well, as with `install`: or else the new folder would stay empty until the wait is over.
"Nowhere else": as `enable` today, a version that is too young waits. If it was enabled, the new folder gets what the others have.

At the end the answer names the programs: "Done. Automatic updates are enabled: exa-search (Universal, Claude Code, Antigravity)."

## 5. `enable` tells where the skill is, and where it is not

It asks nothing, puts the skill nowhere new, and answers so (the wording is yours):

```
exa-search (Universal, Claude Code) ENABLED
It is updated from GitHub: exa-labs/agent-skills. The latest version is installed.
These have a folder here, but not this skill: Antigravity, LM Studio. If it is wanted there too: skill-refresher install https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search Antigravity LM Studio
A copy that somebody puts into another program's folder is found at the next daily check and updated from then on.
```

It must read as a choice, not as something still to be done: agents do what an answer seems to ask for. `enable --all` says the last two
things once at the end, without the ready command. The skill for agents says both too.

## 6. Nothing new asks an agent

Only the start without a command, and `install <address>` without programs, both in a terminal, ask anything; the rest never does, in a
terminal neither. A test runs every other command in each of its forms in a real terminal without typing anything, and each must end by
itself; and the two that ask end by themselves without a terminal.

## 7. The number is 0.6.1

In both scripts, and the heading of `CHANGELOG.md` becomes 0.6.1 (0.6.0 was never out). The developer has installed 0.6.0 from this checkout: with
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
colours of a row in each of its states; what a chosen program gets, enabled or not, while a version waits; back from every question;
over ten programs; the scheduler's task disabled; the folder that an installer has left. The chains `several`, `sources` and `lies`, and a hundred at random with a new seed. Then the reviewer, with this brief and the
change alone. Their findings mended, then the whole suite once: Windows (`--together 4`), WSL, WSL with bash 3.2.
The computer is the developer's, they work at it: no windows, one suite at a time.

Commit on `dialogue` by name as you go, with `[skip ci]`; the lead pushes. Your `state.md` lies beside this file.

## Report

By the common rules, in a file `report.md` here, and in it word for word what `tests/demo.py --answers` prints for: the list; the question for one skill and for several; the menu of an enabled skill; the end; `status`; `enable` without a terminal.
The lead shows these to the developer. Ask before you start on something that contradicts the developer's words, changes the format of the state, or makes a command ask that does not today.
