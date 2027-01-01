# The texts (T)

## In short

- Looked at: version 0.8.1, every answer that could be had from runs: 624 different answers of commands and the dialogues of 97 of the 125 scenarios of `tests/test.py` in WSL (made-up homes, every start noted), nine of them on Windows too, the dialogue by `tests/demo.py` on Windows, and seven trials of my own; held against all the strings of the sh script.
- On the whole it stands well: the answers say what was done, what was not, where things went and what to type next, in one voice, and both scripts say the same. An agent can work from them.
- What is not true or leads nowhere is in five places: a wrong command, `enable --all` when one skill is refused, a skill that was put back, an unreadable state, and one that stands in the private file.
- Most other changes are small: commands to be copied that stand in the middle of a line, "not finished" for what waits for the person, three names for one folder.
- On the way I came upon one fault that is no text and deletes a skill's files: T-1.

## Findings

**T-1 (1, rare) A `state` that has lost its end makes the next daily start delete the skill's files, in silence.**
*How*: enable a skill by the tests' recipe, keep only the first 13 to 23 lines of `~/.skill-refresher/demo/state` (from `version` on, no `dir` line, no `end`), then `h.daily(1)` or `h.do('enable', 'demo')`. *Came*: `SKILL.md` and every file that is as the author has it are gone, nothing is moved away. Edited files and files of the person stay. `status`: "demo: it is in no folder now". `enable demo`: "Done. Brought to the latest version: Claude Code.", and the folder is without `SKILL.md`. Cut before `version`, or after the `dir` line, nothing is lost; an empty file or one full of zeros is refused. *Should*: a state that is not whole counts as unreadable, as an empty one does; no promise covers files going without a reason. *Both scripts?* Seen on both. It needs a damaged disk, a break in the power at a bad moment or an editor; `save` itself writes beside and moves. *Where*: `load` looks only at the first line, while `save` checks for `end`; the twin likewise. *What to do*: `load` refuses a state of form 2 without `end`: a line in each script. Then T-5 matters more.

**T-2 (2) See the private file, S-T1.** One of the two scripts; a line or two.

**T-3 (2) `enable --all`: when one skill is refused midway, the answer does not say which, and says "Nothing was changed" though others have just been enabled.**
*How*: scenario `add_all` (GitHub's limit is reached at the third of six skills); also `through_a_proxy`. *Came*: `s0 … ENABLED`, `s1 … ENABLED`, then "skill-refresher: GitHub asks to wait until 15:17: too many requests from this internet address. Nothing was changed.", "s3: GitHub asks to wait … The same command will go on from here.", "Not enabled, for the reasons above: s2, s3, s4, s5.": for s2 no reason stands above. Whoever reads the error output apart reads only "Nothing was changed". *Should*: `CLAUDE.md`: "a plain answer: all that has changed, and all that was asked for but has not, with the reason". *Both scripts?* The sh script: seen. On Windows the same scenario gives the right answer, "s2: GitHub asks to wait until …", as the limit falls on another question there; by reading, a refusal inside `Enable-Skill` comes out without the name there too. *Where*: `enable_for_all` lets `die` of `enable_it` speak; twin `Enable-OneOfAll`, `Write-Refusal`. The dialogue does it right (`enable_one_of_many`: "s2: … "). *What to do*: in `enable --all` a refusal goes out as "s2: GitHub asks to wait until 15:17: … It was not enabled." A few lines in each.

**T-4 (2) A command written wrongly is answered with twenty lines of help and not a word on what was wrong.**
*How*: `enable demo Claude Code`, `status demo`, `update`, `enable demo --days 4`, `disable demo --all`, `install` alone. *Came*: the whole of `--help`, exit code 2. *Should*: the same rule as T-3. An agent that tries `enable demo Claude Code`, which looks right after `install`, does not learn that `enable` takes no programs. *Both scripts?* Seen on both. *Where*: `misused`, `parse`; the twin's `parse`. *What to do*: one line before the help, or in its place (see "How they would look"); `parse` knows the word that did not fit. Small. The test that wants the help alone after a wrong command changes too.

**T-5 (2) `status` gives a command that cannot work.**
*How*: make `state` empty or full of zeros. *Came*: "demo: its state cannot be read. Enable its updates again: … enable demo"; that command answers "there is no public repository  on . Nothing was changed.". *Should*: a command shown helps. *Both scripts?* The line of `status` seen on both, the answer with the two blanks in WSL. *Where*: `status`; `enable_it` uses host and repository of the state that it could not read. *What to do*: `enable` treats such a skill as not enabled yet; or `status` says "disable its updates, then enable them again" (`disable demo` works). A few lines.

**T-6 (2) A skill that is back in its folder is said to be in none.**
*How*: enable, delete the skill's folder, one daily start, copy the folder back, `status`. *Came*: "demo (Claude Code): it is in no folder now; after a month its updates are disabled by themselves": the row names the program that has it. *Should*: "demo (Claude Code) ENABLED", "it was gone and is there again; the next daily check takes it up". *Both scripts?* Seen on both. *Where*: `outcome` asks `missing` of the state before it asks where the skill lies. *What to do*: one more condition and one text.

**T-7 (3) What waits for the person is called "not finished".**
"not finished: ~/…: you have changed SKILL.md in this folder and the new version changes it too, so it is left as it is; take your change back first": nothing was begun, and nothing goes on by itself. For what will be tried again "not finished, it will be tried again by itself" is right. *Where*: `outcome`, `standing`, `what_happened` (errors that begin with `!`). *Should be*: "the new version is not installed: in ~/.agents/skills/demo you have changed SKILL.md, and the new version changes it too. Take your change back first, for example with git stash". It also does away with three colons in a row. A word in three places.

**T-8 (3) Commands to be copied stand in the middle of a line, with a `;` or `.` glued to them.**
`docs/commands.md` wants commands that can be copied. They do stand at the end in most answers; not here: `status` of a skill whose task is off ("…until it is enabled again: CMD enable demo; the wait is 2 days; last checked …"), `disable` without a name ("CMD disable <skill>. They are enabled for: demo second"), a start without a terminal (two commands of 120 letters in one line). `<skill>.` and `demo;` are copied along. *What to do*: the command ends its line; in the rest a line of its own. Three places in each script.

**T-9 (3) A clone with commits of the person: the way out is described and not given.**
"…or, once all that is yours is pushed, put the version in its place by the command install, with the address of its page and the name of the program" (`pull`). Address and program are known there. `install` itself gives the same text when commits are not pushed, so it advises what has just been typed. *What to do*: the ready command from `how`, and for `install`: "it has commits that are not pushed, so it is not replaced: push them first." Small.

**T-10 (3) The note in the skill's folder calms too much.**
It begins "Nothing has to be done", and further on says that the system may clear the files at any time. README: "take back in time what you need". *Where*: `write_note`; the sentences at which the program knows the note again are others. *Should be*: see the table. One sentence.

All else is in the table.

## Held

- "Nothing was changed" stands after every refusal seen that had changed nothing, but for T-3 and two of `disable`.
- What gave way is named, with the program it was in and the place where it lies now; also after a break, and again in `status`.
- The list of programs after `enable` says plainly that it is an offer: "Only if it is wanted there too".
- Several sources or different skills under one name: one command for each, with the programs that have it. Nothing pushes towards one.
- Files that are not in the version: "delete only what you know to be left over" is the right warning.
- Wrong answers in the dialogue: each says what was wrong, that nothing was chosen, and what to type.
- Reasons from git (a merge, a lock, a worktree) come with what helps.
- Missing tools, no systemd, sudo, another system, the sh script in Git Bash: one clear sentence each, the last with the right command.
- Both scripts say the same; where Windows differs, the words fit Windows.

## Meant, and still odd

- "A copy that somebody puts into another program's folder is found at the next daily check …" comes after every `enable`, also the tenth. To a person it is noise; an agent repeats it.
- Git's own words in our sentences: "Please move or remove them before you switch branches".
- "demo (Universal, Claude Code)" in the list of skills that are not enabled names also programs that have another skill of this name.
- The offer "It is easier to leave this to an agent" stands under every `?`, whatever was asked.

## Not looked at

- macOS: launchd's refusals, System Settings; Git Bash's starters by hand. On GitHub's machines.
- 28 scenarios gave nothing to the collection: some start nothing, some I left out because the machine was busy (the finer cases of choosing a source, guards, and several of the dialogue, which I read from `tests/demo.py` instead). Their texts were seen elsewhere or read.
- Read, never seen in a run: no room for temporary files; git fetched something else; "the copy is not the same"; "it stays until the skill is in place elsewhere"; "the program could not be downloaded once more"; "the program was deleted meanwhile"; "updates … stay enabled: cannot write to"; the Windows sentence of T-22.
- No person and no agent was watched reading them: three people and three agents given the same five answers would tell more than I can.

## The table: as it is → as it should be

`CMD` stands for the program's ready command. All are in both scripts unless said otherwise.

| No. | As it is, when, function | As it should be | Why | W. |
|---|---|---|---|---|
| T-11 | "As soon as its version has waited, it comes to these too: Universal." `install`, nobody else has it (`to_come`) | "When its wait is over, it is installed into: Universal." | "too" is untrue; "comes to" is no English for it | 3 |
| T-12 | "Replaced in Universal: with an empty or damaged SKILL.md." (`what_was_there`) | "Replaced in Universal: a skill with an empty or damaged SKILL.md." | reads as if the damaged one had been put there | 3 |
| T-13 | "the one from GitHub: maker/skills, folder skills/demo, another repository, which has this name no longer in Claude Code, which stays as it is" (`until_now`, `tell_change`) | "the one from an earlier repository of the same name, GitHub: maker/skills (folder skills/demo), in Claude Code, which stays as it is" | cannot be read | 3 |
| T-14 | "the repository that demo is from has the name maker/skills no longer: another one on github.com has it now. Nothing was changed." (`enable_it`) | "…: another one has it now, so nothing is taken from there. Nothing was changed. If you know where the skill is now: CMD enable <address of its page>" | no way out is named; and it is "GitHub" everywhere else | 3 |
| T-15 | "the repository GitHub: no/such was not found, or it is closed" (`reach`); elsewhere "there is no public repository no/such on github.com" (`enable_it`) | "the repository GitHub: no/such was not found, or it is private", in both | "closed" is not said of repositories; one state, one sentence | 3 |
| T-16 | "nope is in no folder of a known program. Nothing was changed. To install it …" (`not_installed`, `none_from_there`, `enable_all`) | "no program on this computer has a skill nope. Nothing was changed. …"; for `enable --all`: "no skills were found on this computer." | "known" is known only to the script | 3 |
| T-17 | "Codex has no folder on this computer yet." "Codex reads the universal folder, so the skill has no copy of its own there." (`targets`, `reads_shared`) | "Codex reads the skills in Universal (~/.agents/skills), so it needs no copy of its own." The first line only where the program gets a folder of its own | "has no folder" sounds like a fault; "universal folder" occurs only here | 3 |
| T-18 | "They stay until the author changes them; to have the author's now: CMD install …" (`unlike`) | "…; to have the author's now (yours are then moved away): CMD install …" | `docs/commands.md`: no command may replace what the text beside it does not name | 3 |
| T-19 | Full paths in reasons and refusals: "/home/…/.agents/skills/demo is another skill of the same name" (`went_wrong`, `none_from_there`, `can`, `save`) | `~/.agents/skills/demo`, by `short` | `~/…` in every other line of the same answer; full paths show the user's name when pasted into an issue | 3 |
| T-20 | "Where to update my-notes from? It was not found.", and its `?` (`set_source`, `help_source`) | with: "If you wrote this skill yourself, there is nothing to update: go back." | whoever has own skills has no answer to the question | 3 |
| T-21 | "Nothing has to be done. What stood in the way … what is not there any more is gone." (`write_note`) | "If you need any of it, copy it back soon: the system clears this folder by itself. Otherwise nothing has to be done. This note may be deleted." | T-10 | 3 |
| T-22 | "It is installed, but it updates nothing any more and cannot uninstall itself." (Windows, PowerShell restricted) | "The program is still installed, but it updates nothing any more and cannot uninstall itself." | "It" follows "Nothing was changed" and has nothing to stand for | 3 |
| T-23 | "the wait is 2 days; last checked …" (`status`) | "new versions wait 2 days; last checked …" | the dialogue and `enable` say it so; "the wait" can be taken for what is still left | 4 |
| T-24 | "not enabled for any skill yet. To begin: CMD" (`status`) | "…: CMD enable <skill>, or in a terminal CMD" | an agent that runs it gets an error | 4 |
| T-25 | "skill-refresher: Say which one: …", "There is no other program …" | small letter after the name, as in all the others | one manner | 4 |
| T-26 | "automatic updates are not enabled for any skill." (`disable demo`) | with "Nothing was changed.", as `disable --all` has it | one manner | 4 |
| T-27 | "It is updated from GitHub: a/b now, and no more from GitHub: c/d." (`what_happened`) | "It is now updated from GitHub: a/b, no longer from GitHub: c/d." | "no more from" is not idiomatic | 4 |
| T-28 | "Automatic updates of demo are disabled: that had been broken off before." (`go_on_all`) | "Automatic updates of demo are disabled now: an earlier command to do so had been interrupted." | what "that" is nobody can tell | 4 |
| T-29 | "New versions wait 5 days now, until now it was 2." | "New versions now wait 5 days instead of 2." | shorter, and no "now" twice | 4 |
| T-30 | "New versions are not installed on the day they come out, but when they have stood for a while"; "when it has stood for some days" (`help_action`) | "…, but some days later"; "some days later" | "stood" is not said of versions | 4 |
| T-31 | "The same without questions: CMD install … Universal Antigravity" before anybody has chosen | "For example, without questions: …" | it is not the same as what will be chosen | 4 |
| T-32 | "since 2026-Jun" in the list of sources | "since June 2026" | as people write it | 4 |
| T-33 | "--safe-days takes a number from 0 to 30. Nothing was changed.", exit code 1 | exit code 2 | `docs/commands.md`: 2 for what was written wrongly | 4 |
| T-34 | "the new version: https://…/compare/…" for a skill that is in no folder (`status`) | no such line | nothing is going to be installed | 4 |
| T-35 | "Now in /var/tmp/…/agents-skills-demo, until the system clears it." | "… It is there until the system clears it: /var/tmp/…/agents-skills-demo" | the comma is copied along with the path. The note's own words stay | 4 |
| T-36 | "The skill itself stays where it is." (commands), "stays in its place" (dialogue) | the first in both | one manner | 4 |
| T-37 | "It will do everything for you." (`help_out`) | "It does the rest, and asks you if the source is not certain." | it will ask | 4 |

## How they would look

A wrong command (T-4), exit code 2:

```
skill-refresher: enable takes one skill, and here are more words: Claude Code. It enables updates in every program that has the skill. Nothing was changed.
To put the skill into certain programs: CMD install <address> <programs>
All commands: CMD --help
```

`enable --all` with a refusal (T-3):

```
s0 (Universal) ENABLED
    Automatic updates are enabled now, from GitHub: maker/s0. The latest version is installed.
s2: GitHub asks to wait until 15:17: too many requests from this internet address. The same command will go on from here.
Not enabled, for the reasons above: s2, s3, s4, s5.
```

`status` (T-6, T-7, T-8, T-23):

```
demo (Universal) ENABLED
    updated from GitHub: maker/skills, folder skills/demo
    the new version is not installed: in ~/.agents/skills/demo you have changed SKILL.md, and the new version changes it too. Take your change back first, for example with git stash
    new versions wait 2 days; last checked 2027-01-01
pdf (Claude Code): nothing is updated, its task is disabled in the system's scheduler, or is gone
    updated from GitHub: maker/pdf
    new versions wait 2 days; last checked 2026-12-20
    To enable it again: CMD enable pdf
```

`disable` without a name (T-8):

```
skill-refresher: say which one. Automatic updates are enabled for: demo, second. Nothing was changed.
For example: CMD disable demo
```

## Words

| For | Word | Strays |
|---|---|---|
| how long a version is held back | new versions *wait* N days; a new version *waits until* | "the wait is", "has waited", "stood for a while" |
| `~/.agents/skills` | *Universal* | "universal folder"; "shared folder" only in README, where it is explained |
| what had to go from its place | *moved away*, and where it is now | "moved out of", "taken out of", "replaced": each has its own sense (files, a second copy, a whole skill) and may stay, if "moved away" is used in explanations only |
| a repository that is not open | *private* | "closed"; "no public repository" |
| the site | *GitHub* | "github.com" in two refusals |
| what the person types | *address of its page* | none |
| nothing was begun and the person is needed | *not installed: reason* | "not finished" |
| it will go on by itself | *not finished, it will be tried again by itself* | none |
| interrupted work | *interrupted* in what people read | "broken off": understood, but reads like a translation; change it only everywhere at once |
| the programs with skills | *program* | "known program" |
