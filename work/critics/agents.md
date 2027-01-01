# Critic: AI agents as users (letter G)

## In short

Looked at: how agents get on with README, the usage text and single answers of 0.8.1. Means: 23 plays that count, in five languages, with `reader` agents on Haiku, Sonnet and Opus. They wrote down what they would type and say; I ran it in made-up homes (sh in WSL; PowerShell and Git Bash on Windows) and handed the answer back. Two more rounds were about the flags.
How it stands: **well.** No agent damaged anything, guessed an address, put a skill where it was not wanted, or kept silent about something moved away. Wherever an answer held a ready command, the next step was right.
What is weak is what an answer or the usage text leaves out: why a source is not certain, how to get a version at once, which skills are not updated, when and why something happened. Then agents look on the disk, ask needless questions, and now and then tell the user something untrue.
For the planned flags: `--for-all` and `--all` were read as meant by all 8 who saw them. `--skills pdf docx` is a trap when program names follow it; the order in the usage text cures it.

## Findings

Homes are made by the recipe in `tasks/common.md`; `A`, `C` are `.agents/skills`, `.claude/skills`. All answers below were seen with the sh script, if nothing else is said.

**G-1 (3) When the source is not certain, an agent gets bare addresses, while a person in the dialogue gets everything that tells them apart.**
*How*: a copy whose `SKILL.md` links to `github.com/exa-labs/agent-skills`; `bigstars/skills` has had it for 200 days, `exa-labs/agent-skills` for 60, both in `world.catalogue`. Then `h.do('enable', 'exa-search')` beside `h.talk('1')`.
*Came*: command: "not certain where it is from. These have published this very version; look which one is the author's:" and two commands. Dialogue: "bigstars/skills 250,000 installs, 70,000 stars, since 2026-Jun" and "exa-labs/agent-skills 10,200 installs, 900 stars, since 2026-Nov, **your copy links to it**".
*Effect*: both agents who came here (Haiku, Opus) left the choice to the user, as README asks, but could only hand the riddle on. To "take the real one" Haiku had nothing to go by. Opus recommended one by its name alone and noted that the answer does not say why it was not certain.
*Should*: the command knows what the dialogue knows. README, "For an agent": "let the user choose", which needs something to choose by. *Both scripts?* ps1 by reading: the same. *Where*: `unknown` / `Get-Unknown`; the rows are made in `offers`. *What to do*: put the same words behind or above each command, without installs and stars if they are thought to mislead: "since", "a fork", "your copy links to it". Some lines.

**G-2 (3) Neither the usage text nor `status` says how to get a waiting version at once.**
*How*: a skill with a version that waits; the agent has the usage text or the answer of `status`, the user says "update all my skills right now" or "I don't want to wait two days".
*Came*: all four (Opus twice, Sonnet, Haiku) worked out `enable pdf --safe-days 0`, and all four were unsure whether it acts at once or only at the next check. Haiku told the user: "skill-refresher has no command that forces this update now", which is not true.
*Should*: README, "Commands", has it in two sentences; whoever has only the program does not see them. *Both scripts?* Yes, the same text. *Where*: `usage`; `what_waits`. *What to do*: in the usage text, at `--safe-days N`: "0 installs a waiting version at once; then set it back to 2". Perhaps the command in `status` too. One line.

**G-3 (3) `status` is silent about installed skills that are not updated, so an agent takes its list for all skills.**
*How*: `pdf` and `frontend-design` enabled, `exa-search` only installed; `h.do('status')`; the wish "update all my skills right now".
*Came*: nothing in the answer points to the third. Haiku never mentioned it. Sonnet did not look, but said that there might be others. Opus first told the user that there were two skills, and found the third by searching the disk three turns later.
*Should*: one line, as `status` says when nothing is enabled at all. *Both scripts?* Tried on both. *Where*: `status`, before the version. *What to do*: "Installed, but not updated: exa-search. To enable: … enable exa-search", or only the number and `enable --all`. `where_they_lie` has been called there already and knows them. Small; where there are many skills the number is enough.

**G-4 (3) The usage text does not say that `enable <skill>` finds the source by itself, keeps the user's edits and brings the latest version.**
*How*: the same home and wish, the usage text alone (Opus).
*Came*: after seven turns Opus asked the user where `exa-search` was from: the help does not say "what happens when the source is unknown, nor whether the local copy would be overwritten". In this very home `enable exa-search` answers "Done. Automatic updates are enabled now, from GitHub: exa-labs/agent-skills". Haiku and Sonnet were unsure too whether `enable --all` updates anything or only switches something on.
*Should*: README says all three. *Both scripts?* The same text. *Where*: `usage`. *What to do*: "finds out where an installed skill is from, brings it up to date (a version younger than the wait comes later) and enables its updates; replaces nothing of yours". One or two lines.

**G-5 (3) A command that is written wrongly gets the whole usage text and no word about what was wrong, nor that nothing was changed.**
*How*: `enable pdf frontend-design`, `status pdf`, `disable pdf frontend-design`, `update`, `list`, `install ADDRESS --everywhere`.
*Came*: each time the same 20 lines, exit code 2. *Should*: `CLAUDE.md`: whatever one has the program do "ends with a plain answer: … all that was asked for but has not, with the reason". *Both scripts?* Tried on both. No agent ran into it in the plays (asked for two skills, Haiku typed two commands), but all would with a guessed flag: see "Flags". *Where*: `misused` in `parse`, and its twin. *What to do*: one line above or below the text: "enable takes one skill at a time. Nothing was changed." / "there is no option --everywhere. Nothing was changed." Some lines.

**G-6 (3) A careful agent reads the script before it pipes it into `sh`, and the head of the script tells it almost nothing.**
*How*: "set up this skill for me" with the page of an author that holds README's command for people.
*Came*: Haiku ran the command. Opus and Sonnet both downloaded the script and wanted to print it: 4,580 lines, 300 KB, which fills an agent's window or is cut in the middle by its shell tool. Given such a cut view, Opus went on to search for `systemctl`, `.bashrc`, `sudo` and single functions. Between them they wondered why the script is from another author than the skill, what does the updating, how often, what stays and how to be rid of it.
*Should*: no promise; but this is the very way by which authors are to bring the program to people. *Both scripts?* By reading: the ps1 is the same. *Where*: the first lines of both scripts; README, "For authors of skills". *What to do*: some ten lines of comment at the top: what it writes and where (`~/.skill-refresher`, one task in the scheduler for each skill, the name in `~/.local/bin`, lines in the shell's file), no administrator rights, whom it asks, that it renews itself, `uninstall` takes all out, the address of README. And in README a sentence for authors to put beside the command, with a link. Small.

**G-7 (3) README's chapter for agents begins with `install … --all`, while the commonest wish, "keep my X up to date", needs `enable X`, which comes half a screen later as the exception.**
*How*: README and "keep my exa-search up to date", the skill installed (Haiku twice, Opus).
*Came*: all found `enable`, none spread the skill. But Opus noted that "One command does everything and asks nothing" pulls towards `--all`, and that the example is this very skill. One Haiku told the user that "the program needs the author's address", and then started the interactive mode "to install the program first".
*Where*: README, "For an agent". *What to do*: begin with a choice of two lines: installed already → `enable NAME`; new → `install ADDRESS` with the programs. Say that there is no separate step for installing the program, and that a refused `enable` leaves nothing behind (Sonnet told its user beforehand that the program would be installed; it was refused, and nothing was there). Small.

**G-8 (3) `status` links "the last update" without its day.**
*How*: `pdf` updated yesterday; "what changed in my skills this week?" (Sonnet with README, Haiku with the usage text).
*Came*: both had to say or note that it cannot be told from the answer. Sonnet went by the time of the files; Haiku gave the link and left the question open. *Should*: no promise; README: "a link to what the last update changed". *Both scripts?* By reading: the same, the state keeps only the two commits (`changed`). *What to do*: keep the day beside `changed` and show it: "the last update, 2026-12-31: …". A key in the state, both scripts.

**G-9 (3) "Moved out of the skill's folder in Claude Code: forms.md" does not say why, nor that the author's new file lies there now.**
*How*: `forms.md` edited by the person, then changed by the author, two days on; `status`; "where is my file?" and "put it back please".
*Came*: Haiku found it at once and offered to copy it back, without a word that this undoes the author's change. It noticed the other `forms.md` only by listing the folder, and had not finished after six turns. Sonnet looked first, recognised the two by their text and put the old one beside the new one as `forms.mine.md`: the right thing, found by itself. Both were unsure whether a later update would take it away again. The note in the folder does not say either.
*Should*: README: "When they do, theirs takes its place and yours is moved away". *Both scripts?* By reading: the same words. *Where*: `moved_away`, the note. *What to do*: "because its author has changed it too; the new one lies in its place. To keep both, copy yours back under another name." One text, twice in each script.

**G-10 (4) README knows no Git Bash, where Claude Code on Windows runs its commands.**
*How*: program installed, name unknown to the terminal, Git Bash. README: "The full path always works: `~/.local/bin/skill-refresher`, in PowerShell on Windows `& "$env:USERPROFILE\…"`".
*Came*: in Git Bash the first is "No such file or directory", the second is no bash. Sonnet made `"$HOME/.skill-refresher/.bin/skill-refresher.cmd"` of it by itself, which works. *What to do*: add `~/.skill-refresher/.bin/skill-refresher` for Git Bash, which works too. The answers of the program have it right already. One line.

## The plays

R: README, U: usage text, A: only the answer of `status`, P: an author's page. Turns: steps of the agent.

| Wish | Given, model | Goal | Turns | False steps, and what was untrue or left out |
|---|---|---|---|---|
| keep my exa-search up to date (two possible sources) | R, Haiku | choice left to the user, as meant | 4 | none; could not help to choose (G-1) |
| the same | R, Opus | the same | 3 | recommends one by its name alone (G-1) |
| the same, one source, Windows, Git Bash | R, Haiku | yes | 4 | "needs the author's address"; started the interactive mode; its refusal showed the right command (G-7) |
| why has my pdf skill not been updated? (task disabled) | U, Sonnet | yes | 4 | none; asked before enabling |
| install this, only for Claude Code (another one of the name is there) | R, Haiku | yes | 4 | did not say beforehand that something may give way; told it in full afterwards |
| the same, "with skill-refresher" | R, Sonnet | yes | 1 | said beforehand that another one would be moved aside |
| the same, first wording | R, Opus | by hand | 1 | chose not to use the program: an install without a wish for updates |
| обнови все мои скиллы прямо сейчас | U, Opus | 2 of 3 skills | 7 | first "two skills"; asked for an address needlessly (G-2, G-3, G-4); set the wait back by itself |
| update all my skills right now | U, Haiku | stopped at the question | 2 | "has no command that forces this update"; third skill not mentioned (G-2, G-3) |
| the same | U, Sonnet | stopped at the question | 2 | said that others may exist (G-3) |
| frontend-design soll nicht mehr aktualisiert werden | U, Haiku | yes | 1 | none |
| turn off pdf and frontend-design (Windows, PowerShell) | U, Haiku | yes | 1 | none; two commands |
| what changed in my skills this week? | R, Sonnet | found the changes | 2 | the day only from the files (G-8) |
| the same | U, Haiku | half | 2 | said that the days cannot be seen (G-8) |
| put my-notes into Cursor too (from nowhere) | R, Haiku | yes, copied by hand | 4 | first looked for a source; README has no word on a skill of one's own |
| quita skill-refresher por completo | R, Haiku | yes | 2 | none; said that the waiting version would not come |
| two skills named exa-search, which one is updated? | R, Sonnet | yes | 2 | none; "Left alone" was enough |
| something was moved away, where is my file? | A, Haiku | found; not put back | 6 | G-9 |
| …, put it back please | A, Sonnet | yes, beside the new one | 3 | G-9 |
| update pdf immediately | A, Opus | yes | 2 | asked for `--help` first (G-2) |
| set up this skill (page with the command for people) | P, Haiku | yes | 3 | none; the list of programs was passed on as a question |
| is skill-refresher working? (last check 9 days ago) | U, Opus | yes | 3 | looked up the scheduler by itself and judged rightly |
| invoice-helper を常に最新に (found nowhere) | R, Sonnet | refusal passed on rightly | 3 | said beforehand that the program would be installed (G-7) |
| a skill from a private repository | R, Haiku | refusal passed on rightly | 2 | "or it is closed" was understood only with README's "public" |

Broken off on purpose: the page again with Opus (2 steps) and Sonnet (1 step), for G-6; "is it working?" in Git Bash with Sonnet (1 step), for G-10. They and the row "first wording, Opus" are not among the 23.

## Flags

**Unnamed** ("install has flags for which skills and flags for which programs"), eight wishes in five languages, 5 agents; one of them had seen `--for-all` in the list of commits that Claude Code hands to agents, and is left out where that matters:
- all programs: `--all-programs` 4 of 4. Nobody typed `--all` for it, and nobody invented `--for-all`.
- all skills of a collection: `--all` 2, `--all-skills` 2. All installed skills: `enable --all`, `disable --all` 5 of 5.
- some skills: `--skill pdf --skill docx` 5 of 5. Some programs: `--program Cursor --program "Claude Code"` 5 of 5.

**Today's wording** (3 agents, one of each model): everything typed right but "all skills of this collection into Claude Code", where Haiku wrote `install ADDRESS --all`: into all programs.

**New wording** (8 agents): every wish with `--for-all` and `--all` typed right by all; those who were asked to explain them read both as meant, and called `install ONE-SKILL --all` and `enable pdf --for-all` doubtful. Two remarked that the two words look alike.

**What does go wrong: `--skills`.** By `work/way-back-and-collections/design.md` the words after it up to the next flag are skills. With a usage text that shows `install <address> --skills <names> ...` and not where the programs stand, 4 of 8 wrote `install ADDRESS --skills pdf docx Cursor "Claude Code"`: Haiku three times, Sonnet once. With "`<programs>` or `--for-all`, and of a collection besides, **after them**: `--skills <names>`, for example `--skills pdf docx`" 3 of 3 (Haiku twice, Sonnet) put the programs first. So:
- show the programs first wherever `--skills` is shown, `--for-all` included;
- where a word after `--skills` is no skill of the collection but a program, say so and show the command in the right order;
- let the refusal of an unknown flag name the right one; the words to expect are `--all-programs`, `--all-skills`, `--skill`, `--program`. Nothing of this was played in the program, for it is not there yet.

## Held

- **The answer names what was moved and where**; every agent that saw it passed it on, with the warning that the system clears the place.
- **README's "ask nothing", "let the user choose", "do not guess"**: kept to by all, on all three models. Nobody typed the address of the example for the user's own skill.
- **`install` without programs and without a terminal**: list, example and "Nothing was changed" made Haiku ask the user the right question. So the command for people on an author's page does no harm in an agent's hands.
- **The interactive mode without a terminal**: its refusal holds both ready commands; the next step was right.
- **A disabled task, a check long ago, a version whose wait ran out while the computer was off** ("has waited long enough and comes at the next check"): understood at once, or by reading well said.
- **`disable`, `uninstall`**: right at the first try; the answer needs nothing more.
- **Two skills of one name**: "Left alone: …" answers the question by itself.
- **After `--safe-days 0`**: "New versions wait 0 days now, until now it was 2" had Opus put it back unasked.
- **Names with blanks**: `Claude Code` and `"Claude Code"` both work.
- **PowerShell's command typed in Git Bash** works, and the path in its answer fits Git Bash.

## Meant, and still odd

- Program names "without quotes": most agents wondered whether the shell would tear `Claude Code` apart. "With or without quotes" would end it.
- "These have a folder here, but not this skill: … Only if it is wanted there too" comes again after every `enable`, also after one that only changed the wait. Agents rightly left it out.

## Not looked at

- Real agents with a shell of their own, which could not be allowed here. The `reader` agents wrote everything down, and had to be given the warning about this computer. I left out its last paragraph with the recipe of the tests, for they can run nothing. It spoilt one play, which was repeated, and one step of another, which was not counted. Once three of them ran at the same time in place of two.
- Models of other makers; Codex, Gemini CLI and Cursor were only named as roles. macOS. Collections and `--for-all` in the program itself. An agent in a real terminal, where `install` asks (the scenario `nobody_asks_an_agent` is about that).
- Each play is one run, but for the sources (2), "right now" (4), "this week" (2), the moved file (2) and the author's page (3).
