# A person meeting the program for the first time (F)

## In short

- Version 0.8.1 (`critics`, 44e652a), the twelve walks in the real dialogue and by commands, in made-up homes: all on Windows (ps1), the main ones and the closed window also on Linux (sh, WSL, 80 columns).
- A second player (Haiku) did walks 1, 2, 3, 7. The first player had README and the screens, but also `CLAUDE.md` and `ARCHITECTURE.md`, which were loaded unasked: not a wholly fresh eye.
- The main road is good: paste, choose "all", answer two questions, done; disabling, a disabled task, a silent host and `uninstall` are clear.
- One trap: `1` typed on a help screen installs the program and its skill into every agent program, without a question.
- What goes wrong later is mostly silent in the dialogue (an edited file, another skill of the name, a waiting version); only `status`, which README files with the commands "for agents", knows it.

## Findings

**F-1 (1) On the help screen of a question, `1` installs the program and a new skill into every agent program at once, though the help above it says to type the numbers of skills and that nothing changes yet.**
*How*: fresh computer, the README command; at "Choose skills" type `?`, then `1` (meaning the first skill, exa-search). Same at "Where to update exa-search from?" (`1`, `?`, `1`, meaning the first source).
*Came*: `skill-refresher (Universal, Claude Code, Antigravity, Kode, LM Studio, OpenClaw) ENABLED … Installed into:` all six; on disk the program, a scheduler task, the PATH change / `~/.local/bin`, six new skill folders. The help screen no longer shows the skill list, only `-1) Back to the question` and `1) Install the program as a skill for agents`, under "Type the numbers of those whose automatic updates you want … for example 1 3. Nothing changes on this computer until you have answered the questions that follow." I nearly did it myself (typed a number there in walk 1).
*Should*: nothing changes (that sentence; README: "Until you enable something, nothing on the computer changes"; `ARCHITECTURE.md`: the skill is "Never installed unasked"). Against the weight: the row does say "Install", and it can be undone, but `uninstall` leaves the six copies (F-9).
*Both scripts?* Both tried. *Where*: sh `help_out` (~4125, `! reply || give_skill`), ps1 ~4391. *What to do*: ask a yes/no that names the programs before installing, or give the row a word or a number that no list uses; a few lines.

**F-2 (2) Enabling several skills in the dialogue leaves a different skill of one name out without a word, and from then on it is seen only under "Install into other programs".**
*How*: LM Studio has its own `exa-search`; the first list shows `exa-search (Universal, Claude Code, LM Studio, Cursor)`. Type `5` (all), `7` (nowhere else), `2`.
*Came*: "Updates will be enabled wherever these skills are installed", in the rows only "LM Studio has 1 of 4"; the answer says `exa-search (Universal, Claude Code, Cursor) ENABLED`, nothing about LM Studio; neither the list nor the skill's screen has LM Studio afterwards; only the rows under "Install into other programs" say "LM Studio will replace another skill of this name". `enable --all` and `status` do say "Left alone: ~\.lmstudio\skills\exa-search, another skill of this name…".
*Should*: "all that was asked for but has not, with the reason" (`CLAUDE.md`). "Which one is mine" cannot be answered from the dialogue. (`docs/dialogue.md` leaves it out because "that has been in the question": true with one skill chosen, not with several.)
*Both scripts?* Both. *Where*: `tell_it` (`[ -n "$asking" ] || left_alone`), ps1 `Write-Answer` ~3412. *What to do*: say it in the dialogue too where no question has, and on the skill's own screen (which now shows only what nobody can choose). A few lines.

**F-3 (2) The dialogue says "The latest version is installed" about a skill whose file the person has edited.**
*How*: enable all; add a line to `~/.agents/skills/pdf/SKILL.md`; `skill-refresher`, choose pdf.
*Came*: "It is updated from GitHub: anthropics/skills. The latest version is installed." `status` at the same moment: "these files are not as the author has them, edited or damaged: SKILL.md".
*Should*: the sentence the code has for this, "…but not all its files are the author's". It depends on a mark that only a check of the skill writes, so opening the screen never has it.
*Both scripts?* Both. *Where*: `standing`/`unlike`, `one_enabled` (sh ~4308); ps1 `Get-Standing` ~3157. *What to do*: compare the files before the screen is shown (no host is asked); a few lines.

**F-4 (2) The help at "How many days" says that with 0 a new version comes at the next daily check; it comes at once.**
*How*: a version is waiting; skill, "Change how long they wait", `?`; then `0`.
*Came*: "With 0 days a new version is installed at the next daily check", then "Done. Brought to the latest version". README says "installs it at once". Whoever wants it now and reads the help thinks this is not the way.
*Both scripts?* Both. *Where*: `help_days` (sh ~4144), ps1 `Get-HelpDays` 4410. *What to do*: one sentence.

**F-5 (3) "I want the new version now" has no answer of its own: one has to guess "Change how long they wait", type 0, and remember to come back.**
*Came*: the skill's screen offers Install into other programs / Change how long they wait / Disable. After 0: "New versions wait 0 days now, until now it was 2", and it stays 0 (`status`: "the wait is 0 days"): that skill has lost the protection. Both players went this way; the second named it one of the three worst.
*What to do*: a row "Install the new version now" while one waits, which leaves the wait alone.

**F-6 (3) What a person comes back to ask is mostly not in the dialogue.**
*Came*: (a) the list shows `ENABLED` while a version waits, and while GitHub has not answered for nine days (only the skill's own screen says so); (b) after the author's change has replaced my edit, neither list nor screen says that my file was moved to the temporary folder, which the system may clear; (c) "what has changed since last week": the dialogue has nothing; `status` has "the last update: …/compare/<40 characters>...<40>", with no date, only the last one, and of the whole repository, not the skill's folder (not tried at the real GitHub). README sends people to the dialogue and files `status` under commands "for agents".
*Both scripts?* (a), (b) tried on Windows; (b) by status only. *What to do*: a mark in the row; on the skill's screen the lines that `status` has for it, and a date for the last update. Some dozens of lines.

**F-7 (3) A new skill from a page cannot be installed from the dialogue, and the program never says there that it can install at all.**
*Came*: the dialogue lists only installed skills. With none: "Install a skill first, then start this again." README under Commands gives `skill-refresher install <address>`, which a person without the program does not have; the line that works from nothing for a person ("With a question, for people only") stands under "For authors of skills".
*What to do*: a row "Install a new skill" (paste an address), or at least that sentence on the empty screen and the human command under Installation.

**F-8 (3) "Into Cursor too, and into the program I installed yesterday" finds neither.**
*Came*: pdf lies in Universal only; "Where else to install it" lists Claude Code, Antigravity, Kode, LM Studio, OpenClaw: no Cursor, and no word that Cursor reads Universal (the `?` there names no program; "Codex, Cline and dozens…" stands only where Universal is itself a row). A program whose folder does not exist yet is not listed and nothing says so. `install pdf Cursor` answers "the address must be a page on github.com, gitlab.com or codeberg.org: pdf", and `status` gives "anthropics/skills, folder skills/pdf", no address to paste.
*What to do*: under the question, one line naming the programs of this computer that read Universal, and what to do for a program that is not listed; accept the name of an enabled skill in `install`. Small.

**F-9 (3) Taking it all off: the dialogue stops half way, and `uninstall` leaves the program's own skill everywhere.**
*Came*: "Choose all", "Disable automatic updates" ends with "The skills themselves stay in their places": no word that the program stays or of `uninstall`. After "Yes" to the skill for agents, `uninstall` says "The skills stay where they are" and `skill-refresher/SKILL.md` remains in six programs, telling agents about a program that is gone.
*What to do*: name `uninstall` after disabling all; have `uninstall` remove its unchanged own skill, or name it with the folders.

**F-10 (3) A private repository is answered with "was not found, or it is closed. Check the address and paste it again."**
*Came*: as said, for a correct address of a closed repository; nowhere on the screens that private ones cannot be used. README has it in one line deep under "Technical details".
*What to do*: "…private repositories are not supported." One sentence, both scripts.

**F-11 (3) The help replaces the list it speaks of.** "Type the numbers of those… for example 1 3" is shown without any skill to number; `5` answers "There is no 5". Same root as F-1. *What to do*: "Esc, then type the numbers", or keep the list in sight.

**F-12 (4) Enter does nothing and says nothing**, most felt at "We recommend 2 days. How many days to wait?", where it reads as "take the recommendation": another `>` appears. *Where*: `reply` (`'') continue`). Take 2 there, or say "Type a number".

**F-13 (4) Small words.** Choosing the wait that a skill has already, in the dialogue, answers "Nothing was changed: automatic updates had been enabled before", which is not what was asked. `uninstall`: "gone, and with it: … the folder ~\.skill-refresher\.bin in the PATH variable of your account" reads as if the folder were in it. The note about moved files begins "Nothing has to be done" and goes on that the system may clear them at any time.

## Held

- Nothing on disk changes at any question left by Esc, -1 or Ctrl+C.
- First screen to done: three questions (skills, where, days); the answer names each skill, its source and what was left out.
- Two sources for a name: stars, installs, age and "the first to publish this version" decide it for a person at a glance.
- Disable: two answers, a plain sentence.
- A task disabled in the scheduler is named in the list itself, with "Enable automatic updates again". Best screen of the program.
- A silent host is told on the skill's screen and by `status`.
- `install` takes a `blob/…/SKILL.md` address and a repository's root; a wrong program name lists the right ones.
- Wrong numbers and foreign addresses are answered clearly and the question is asked again.
- Window closed during the work (Linux): no lock left, what was done stays done, the rest is plain in the next list.
- `uninstall` leaves no file of the program and no task; edited files are moved, noted in the folder and named by `status` with the command.

## Meant, and still odd

- Results stay above every later question (`docs/dialogue.md`): after "all" they are some 25 to 35 lines, more than a usual window, and the next question sits under old news.
- A person's `install` question ends in three lines of "The same without questions: powershell …" with program names that the person did not choose.
- "Yes" to the skill for agents puts it into all programs found, also right after "Nowhere else"; the question does not say where.

## The two players

Both stumbled at: which of the two `exa-search` is "mine" (F-2), and the wait left at 0 (F-5). Only the second: "choose it by its number" for `my-notes` leads to "Paste the address", which it took for a contradiction. Only the first: F-1, F-3 (the second did not type on a help screen or edit a file).

## Walks: answers to the goal

All skills: 3 and the offer of the skill. Disable one: 2. New version now: 3, and 3 more to put the wait back. Into another program: 3; Cursor not offered (F-8). New skill for Claude Code: command and 1 answer, not from the dialogue (F-7). What changed: `status` only (F-6). Edited a skill: `status` only (F-3, F-6). Is it running: the list, for a disabled task. Take it off: a command (F-9). Private repository: not possible (F-10). Back, Esc, start again: well.

## Not looked at

- A private repository installed by `git clone` (does git with the person's rights update it?): needs a stand-in that asks for a password.
- Real hosts (the compare page), real Task Scheduler and systemd, macOS, closing the window on Windows, what zsh/bash users are told about PATH, proxy, the hosts' limit with many skills.
- How the screens look in Windows Terminal (colours, scrolling): read through the tests' console.
