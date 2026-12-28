# The second round: what is to be done now

Version 0.6.0 as you handed it over (`7b3ef31`) is accepted but for what follows. It has not gone into `main`, so the number stays 0.6.0 and nothing old
has to be kept working. What stands below under "Version 0.6.0" is the first round: it holds where this part does not say otherwise.

The developer has read the text of the dialogue with all commands and flags and corrected it: their words are at the end of `developer.md`. I have
rewritten `../dialogue-ru.md` accordingly: where the program differs from it, the program is to be changed, in both scripts. Section C is a fault that I
found when I tried the program on a copy of the developer's own skills with the real hosts.

## A. The dialogue and `install`

1. **`-1` stands first in every list**, above 1.
2. **A chosen group**: the question is only "Chosen skills: a, b, c. What to do with them?". Which of them are on already is not said there. The rows are as now.
   "Turn on" for a mixed group: the days are asked once, those that are on already get them without a question of their own. It is so now; see that a test holds it.
3. **One closing line, however many skills there are**, in the same words everywhere: "Done. Automatic updates are on: a, b, c." / "Done. Automatic updates are off: a, b.
   The skills themselves stay in their places." / "Done. New versions now wait 5 days: a, b.", the last one where only the wait was changed. For a single one that was turned on
   add how it stands ("The latest version is installed.", or what waits). The rows with the source that come while several are turned on stay, but only
   for those that are newly on.
4. **A month is written with letters**: "since 2024-Oct", in English whatever the system's language. Whole dates stay as they are, 2026-12-28.
5. **No line breaks of our own inside a paragraph**, anywhere: dialogue, help, errors, what the commands say. A paragraph is one line in the code and in whatever goes into a pipe or a
   file. On a screen the line ends where the window ends, but between words: a terminal by itself cuts a word in two, so the program breaks the line, at the width that the window has
   at that moment. What is left of a row of a list goes on under the beginning of its text. An address, a path or a command to be copied is never broken by us. `--help` keeps its
   columns. One place in each script does this.
6. **Names of programs are the same in the list and in the command**, as people write them: `Universal`, `Claude Code`, `LM Studio`, without hyphens and quotes. The names with hyphens go away from everything that
   is shown (screens, errors, `--help`, README, the skill for agents); as input they are still understood, like every other way of writing. The row is called `Universal`, what it is stands beside it as a remark.
   The example of a command is made of what was found on this computer, in the order that teaches the form: `Universal`, then a program whose name is one word, so that "Universal" does not read
   as a part of the next name, then one with a space in its name: `Universal Antigravity LM Studio`. What is not found is left out. The fixed examples in README and in the skill are this very one.
   No name in the lists may hold anything but letters, digits, spaces, dots and hyphens, or a shell would trip over it: let a test look.
7. After installing: "Done. exa-search is installed: Universal, Claude Code. It will update itself from now on."

## B. What the commands say

- "Harness" becomes "program" wherever a user can read it, as in the dialogue and in README.
- `add <name>` for a skill that is not on this computer says how to get it: the command `install` with `<address of its page>` (by `how`).

## C. One silent copy on GitLab keeps the author from being chosen

What I saw: `browser-use`, whose author has had the version at hand since the beginning of September, is put before a person: "GitLab asks to wait … it is not certain which of them is the author".
GitLab's search had named three copies that have the file by the quick question, born on 2026-11-03, 2026-11-30 and 2026-12-17 by GitLab's own clock. Then GitLab refused while they were looked into: `sift` gives
the whole search up at a limit, and `mute` keeps everybody from being chosen. But a repository that was made after the author had published this version cannot have been the first with it. GitLab refuses often and for hours, and popular
skills have copies there, so this hits just the skills that people have.

- A limit of GitLab or Codeberg met while a candidate is looked into silences this candidate only and does not stop the search. GitHub's limit does stop it, as now.
- A silent candidate counts only if it could change the outcome. Chosen is who had this version first, if the same owner has the oldest folder. So a silent one is left out if its birthday, by its host, is later than
  both moments of the one that would be chosen (`since` of the version and of the folder). It counts as now, and nobody is chosen, if its birthday is not known or is earlier; if SKILL.md links to it; if it is a fork, because
  its parent may be the author and is not known; or if nobody would be chosen anyway: then it may be the author.
- With a single proved source nothing is asked of the log today, so there is no such moment: with silent ones about it has to be found.
- A search itself that is silent (the catalogue, GitHub's): as now.
- The silence may also come later, from the list of pushes of a proved one on GitLab. Apply the same rule there if it comes out simple; if it does not, leave it and say so.
- Why nobody was chosen is said as now, with the host that asks to wait.

Tests, beside `the_choice_no_answer`: a copy on GitLab that refuses its files and was born after the author's version, with and without other copies: the author is chosen; born before it: nobody, and
GitLab is named; linked from SKILL.md: nobody. This is the tricky place of the round: a candidate wrongly left out lets a copy win. Have the reviewer look at it first of all.

## D. A check for PowerShell names

You found twice that a local variable or a parameter with the name of a constant hides it from whatever is called. Let the suite look for that in `skill-refresher.ps1`, as `tests/names.py` does for the sh script.

## E. Documents

Yours: README, `skills/skill-refresher/SKILL.md`, `CHANGELOG.md` (the section on 0.6.0), `docs/testing.md`, `screens.md` (all screens anew, as printed), `tests/demo.py` if it needs it. **Not `ARCHITECTURE.md`: I am shortening it at this
very time**; put the lines that have to change there into your report. The Russian texts are mine too.

## How

- The same branch, `dialogue`, in this checkout; commit by name and push the branch. `main` is not to be touched.
- Nothing beyond this list: the developer is waiting for it. If something else catches your eye, name it in the report.
- No windows on the developer's computer, not even hidden ones: only a console without a window, as `tests/terminal.py` does it.
- GitHub's 60 requests an hour of this address are the developer's too: look at `https://api.github.com/rate_limit` first and leave 30.
- Checks: the whole suite here, in WSL and on GitHub's machines; a reviewer of its own (Opus) for the change of behaviour, C and A5 above all; fixes of behaviour are looked at once more.
- Report in a short last message; `report.md` is replaced by what holds for 0.6.0 as a whole now.

# Version 0.6.0: the new dialogue and the command `install`

You are in charge of the whole piece: design, code in both scripts, tests, documents, review. Start helpers and a reviewer yourself,
accept their work, report once. Nothing has been released, so nothing old has to be kept working for anybody.

## What and what for

The developer has read the dialogue of 0.5.0 and wants it rebuilt: choice by numbers, "back" on every question, turning off as well as
on, something moving on the screen whenever the program is busy, plainer words. And a new command, `install`, which puts a new skill
into the programs of one's choice and turns its updates on: an author of a skill gives it to people in place of an installer of their
own.

- **What the screens say and in which order: `../dialogue-ru.md`.** It is a Russian rendering, line for line, for the developer. The program
  speaks English: the English words are yours, short and plain, for people who do not know the program; the meaning is as given there.
- The developer's own words: `developer.md`. Where they differ from `../dialogue-ru.md`, the latter counts: it was made of them later.
- How it is now: `ARCHITECTURE.md` and the part "The dialogue" of both scripts.

## What is decided

**Questions.** One mechanism asks every question in both scripts; it alone knows what these mean:
- Numbers: every run of digits in the answer is a number, whatever is between them; `2-5` is 2 and 5. A number that is not in the list: say
  which, choose nothing, ask again. Where one is wanted and several come: say so, ask again.
- `-1` as the whole answer, or the key Esc: back, on every question; on the first screen the end of the program. Both are shown in the list
  as in the text. Both stay, because some terminals keep Esc for themselves (JetBrains IDEs go to the editor with it).
- An empty answer, or one of blanks, does nothing: the prompt comes again.
- `?`: help for this question, then the common ending with its own little menu; "back" there leads to the question. Where no source was
  found, an address is wrong or no such skill is there, the text itself says that `?` helps.
- Names, `all`, `y`/`n` and Enter for a default are gone. An address is recognised before numbers are looked for.

**The way through it.**
- Up to 20 skills the list comes at once; above that the folded menu. "Choose all" is the last number of the list.
- One skill that is not on: straight to "where from". One that is on, or several all of which are on: change the wait / turn off.
  Otherwise turn on / turn off, without "turn off" if none is on. "Turn off for all" in the folded menu asks once more.
- Several: the days are asked once and count for all of them, for those that are on already too (for them only the wait changes). Then the
  program works by itself; skills without a clear source are asked about at the end, each with "skip this one". What has been turned on
  stays on whatever happens later.
- "Choose all" leaves out git clones and links into somebody's checkout, as `add-all` does, and says so in the question that follows.
  A clone chosen by its number is meant.
- After "done" the list comes again.
- The question about the program's own skill for agents comes once, at the very first setting-up, as now.
- The step "into which other programs" that an earlier text had is dropped: the developer does not want it.

**The address that a person pastes** is judged at once: is the repository there and open, is this very skill in it, is it like the
user's copy. Today `name_it` / `Resolve-Name`, asked for a known skill with the address of a whole repository that does not have it, take
another skill of that repository which happens to be installed, or the only one there, and the dialogue offers to replace the user's
copy by it. With the skill known, look only for this very skill, by what is in it, then by its name, also in a folder above several
skills; if it is not there, say so and offer nothing else. What is wrong with an address is said right after it, not after the
question about days. For `add <address>`, where the skill is not known, the present way stays.

**`install <address> [program …] [--all] [--safe-days N]`** takes the place of `add … --force-install`, which goes away with its flag.
- Puts the latest version at once into the programs named and turns updates on; later versions wait as usual.
- Without programs and without `--all`: in a terminal it asks (the screen is in the text; it leaves after "done", without the list and
  without offering the skill for agents: somebody else's skill is being installed). Without a terminal it ends with an error that
  holds the programs of this computer, each with its name for the command, and a command ready to be copied. The address is checked
  before that.
- The names: made of the program's display name, lower case with hyphens, `claude-code`, `lm-studio`; `universal` for the shared folder. Compared
  by letters and digits only, in any case, and a run of words counts as one name, the longest first: `Claude_Code`, `"Claude Code"` and
  `Claude Code LM Studio` without quotes all work. An unknown name: refuse, with the list.
- A program that reads the shared folder means the shared folder (`codex`), never a second copy.
- A program named but not found here is still served, and the answer says that it was not found: the user knows better than our guess. The
  question, the list and `--all` hold only the programs found, and always the shared folder.
- Another skill of the same name in a chosen folder is never replaced without a yes: in a terminal ask, else leave it alone and say so; if
  nothing was installed, that is an error.
- `add <address>` of a skill that is nowhere installed names the ready `install` command.
- The developer has not yet said yes to dropping `--force-install`; the lead asks them now and tells you if they want it kept.

**Which programs are here.** A program is found if its folder, the one that holds `skills`, has anything else in it (not counting what the
system puts there, such as `.DS_Store`): installers of skills make the folders of programs that are not there. Checked on the
developer's computer: right for nine of nine folders. One function; `install`, `--all` and the skill for agents ask it.
Display names stand in the folder lists, still one line for each program and the only place where programs are named. `local/npx-skills/definitions.ts`
(from `vercel-labs/skills`, MIT, already credited in README) has most of them; for the rest look at what the program calls itself.
On the screen the shared folder is called the universal folder, as the developer calls it; README says "shared folder" both for it and for
the program's own folder: put that right.

**Busy.** From the start until the first question and between any two of them there is a line with `-` `\` `|` `/` and a few words on what is being done.
The colour of "kept up to date from …" is green by the plain code of 8 colours. Both only in the dialogue and in `install` when it asks: never
in other commands or without a terminal, as agents read those. No colour if `NO_COLOR` is set.

**Ctrl+C** at any moment: the terminal is as it was before (echo, cursor, colour), the animation is gone, temporary files too, nothing is
half done, and cmd does not ask "Terminate batch job (Y/N)?".

**The version** is 0.6.0 in both scripts, with its heading in `CHANGELOG.md`.

Names, functions, the structure of the code and of the tests are yours to decide.

## What has been found out

- **Esc on macOS and Linux**: `esc.sh`, tried in WSL with dash and bash, not yet on macOS. The terminal goes on editing the line itself: `stty eol <Esc>`
  makes Esc a second end of the line, one `dd` reads one line, and a short second look tells the key from an arrow, which begins with the same
  character. What the terminal echoes for Esc (`^[`) has to be wiped.
- **Esc on Windows**: `esc.ps1`, tried in the console with PowerShell 5.1 and in the window of Git Bash (Git 2.50, where PowerShell sees a real console).
  `[Console]::ReadKey` cannot be broken off by Ctrl+C while it waits, as far as is known: look at `KeyAvailable` in a loop instead.
- **A console for trying**: `console.py` starts a program in a console without a window and types into it. A pseudo console (ConPTY, from Windows
  10 1809 on) would give the suite the same thing that `pty` gives it on the other systems, with Esc and Ctrl+C; today it has only a
  pipe there. Take whichever is simpler and steady on GitHub's machines.
- Claude Code reads only `~/.claude/skills`, not the shared folder: checked on 28 December 2026 with its command line (2.1.332) and in the desktop
  app; its documentation names no other. It is in `OWN` already.

Delete `esc.sh`, `esc.ps1` and `console.py` from this folder when you no longer need them.

## Constraints

- Branch `dialogue`, in this checkout. Commit there, your files by name. You may push this branch and nothing else: a push to `main` is an update
  for users. Every push of a script starts the tests on the three systems, the only way to try macOS; push when a run will tell
  something. `STATE.md`, `ROADMAP.md` and `CLAUDE.md` are the lead's.
- `ARCHITECTURE.md`, `README.md`, `CHANGELOG.md`, `docs/`, `skills/skill-refresher/SKILL.md` and `../readme-draft-ru.md` (README in Russian, for the developer) are part of the
  change: edit them yourself. README is the face of the project, for people who know nothing of it: `install` goes into the commands, into "For an agent"
  and first of all into "For authors of skills". In the skill for agents: always name the programs or `--all`; if the user has not said which,
  run it without them, show the user the list, let them choose.
- **The developer's computer.** Nothing is installed or scheduled there and it stays so: every run in made-up home folders. `~/.agents/skills/read-page` is not
  touched. The developer is working at it: open no window, not even a hidden one of Git Bash, it took keys that they were typing; not more than
  8 scenarios at once. No test on the real hosts from here without a look at `https://api.github.com/rate_limit`: they need these 60 questions an
  hour for trying the program.
- Speed gives way to safety: whatever could put a stranger's skill over the user's copy is worse than one more question.

## Where it is easy to go wrong

- The sh script has no local variables, and its whole text is one block. A trap that restores the terminal has to live together with the
  traps that are there (`leave`, `turn_on`, `run`) and with the subshells in which a refusal ends only one skill.
- Under `irm … | iex` the script runs inside the user's own session: no `exit`, no `$script:`, no preferences changed, and nothing left behind: a
  second runspace for the animation, a hidden cursor, a colour. The `.ps1` stays ASCII.
- The animation and other output must not write at the same time; a line longer than the window's width leaves rubbish behind; what is run
  inside `$(…)` must not animate into the result.
- An agent may run commands in a real terminal, where `install` without programs would hang on its question: the line "the same without
  questions" on that screen is for them. No other command ever asks.
- `curl … | sh -s -- install …` has its text on stdin: questions go through `/dev/tty`.
- The limits of GitHub: with many skills the hourly limit may come in the middle. Say what was turned on and until when to wait; the
  next start goes on from there.
- Old tests of the dialogue will fall in large numbers. A test that guards a rule which still holds (another skill of the same name is not replaced
  without a yes; a refusal leaves nothing behind) is carried over to the new screens, not deleted.
- `tests/demo.py` is what the developer will try: it must show the interesting screens, a skill that is on, one without a source and `install` included.

## Review and checks

- The whole suite on Windows, in WSL and on GitHub's four machines, of the version you hand over. The dialogue also in a real console: cmd,
  PowerShell 5.1, pwsh, through the starter and through `irm | iex`; Ctrl+C at a question, during the animation and while files are being
  put in place.
- A reviewer (`general-purpose`, Opus, `high`) gets this brief and the change, not your conclusions; the fixes go to the same one again.
- Read the printed dialogues (`--show`) once from top to bottom as a person who has never seen the program.

## The report

As the common rules say; written to `report.md` here if it is longer than a screen. Besides: what in the text could not be built as it stands,
and the printed screens of the finished dialogue in a file here, `screens.md`, for the lead to read.
