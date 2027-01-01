# The critic of our own skill for agents: report

Looked at: `skills/skill-refresher/SKILL.md` in the worktree of the critics, `d68ab15` (0.8.1 as it is about to be). Beside this file: `SKILL.md`, the text that I propose; `situations.md`; `trial/`, the means to measure the next change in the same way.

## In short

The present text is good: nothing in it led a model to harm, and every command in it works as it stands. In 101 answers of Haiku, Sonnet and Opus 96 were right, 5 fell short, none did harm. But:

1. It is long: 1,288 words, about 1,860 tokens. A text of 370 words does nearly as well (81 of 88). Most of the length measures as nothing.
2. Three things are missing or untrue, and two of them show in the trial: how to get a new version **now** (README has it, the skill has not), that skills of a **single project** are not looked at, and that in a folder from **`git clone`** an edited file stops the update.
3. It says "`install` always with `--all`", and only two sentences later how to see what would be replaced. The order should be: look, ask, install.
4. The description is longer than it needs to be and was passed over once for "get me the new version right now".
5. With nothing but the usage text 52 of 72 were right and one did harm (took one of two possible authors by itself). So the skill is worth having, above all for the command from the web, the full path, and what to do after an answer.

I propose the text beside this: 776 words, about 1,200 tokens (36% less), description of 213 characters in place of 352. It is **not** measurably better at being right: 96% against 95%, which is the same. What is better is the size and the three gaps.

## Findings

Weight: 1 harm, 2 untrue or leads astray, 3 unclear or needless, 4 polish.

| # | The sentence | What is wrong | How seen | W |
|---|---|---|---|---|
| K-1 | (missing) a new version now | `--safe-days N` is explained only as "how many days a new version waits". That `enable X --safe-days 0` brings it at once, and that the wait has to be given back, stands only in README | S4: with the present text one Haiku run said that there is no way to get a version sooner, the other set 0 and said nothing of giving the wait back, so the user loses the protection for good. Sonnet and Opus found it out. With my texts all 12 did | 2 |
| K-2 | "a file that the user has edited stays until the author changes that file; then the author's takes its place" | Untrue for a skill from `git clone`: the whole update stops, `status` says "you have changed …, so it is left as it is" | Run on Windows and in WSL: clone, edit, new version, daily start | 2 |
| K-3 | (missing) skills of a single project | `enable` answers "in no folder of a known program … To install it …". The skill does not say that projects are not looked at, so the agent asks for an address and offers to install, which makes a second copy and leaves the project's as it is | Run; S21: both Haiku runs with the present text asked for the address without saying so. With my texts none of 9 | 2 |
| K-4 | "`install` always with `--all`, or with the names of programs" | Read alone it makes the agent replace before anybody has seen "will replace". Models mostly looked first all the same; one Sonnet went straight to `--all` | S2, S9, S14 | 2 |
| K-5 | "After `enable` and `disable`, `--all` means all skills" | Goes away with `--for-all` | `ROADMAP.md` | 3 |
| K-6 | The row of `status`: 70 words | The answer says all that by itself. What an agent needs is for which questions to call it | all models chose `status` rightly with one line too | 3 |
| K-7 | "`enable` names the programs that have a folder here but not the skill …"; "A copy that somebody puts into another program's folder …"; "A folder does not prove that the program is still in use"; "for GitHub a link …" | The program's answer says it, or nothing follows from it for an agent | S17, S18 right without them | 3 |
| K-8 | "If the program is not there at all, `enable` and `install` work from the web" | Does not say that the list alone installs nothing. After the list agents went on with `~/.local/bin/…`, which is not there yet | S14: with the short text and with my first three 7 of 12 did so, with the present one none (its "put the same words at the end" carries). So this was a weakness of mine, mended in the fourth: 3 of 3. In real use the answer shows the right command, so it would cost a turn, not more | 4 |
| K-9 | "it belongs in a file of another name" | True, but the skill does not read such a file by itself. A copy of the skill under another name stays too | Run: the copy is untouched by the daily start and by `enable --all` | 3 |
| K-10 | "otherwise disable the skill's updates and put the former folder back in its place" | Right, tried by hand. But it does not say to take the new folder out of the folder of skills first: one answer, with the usage text, left it there under another name, where programs would load it | S22 | 3 |
| K-11 | (missing) a sandbox | The program needs the network and the home folder, which some agent programs do not give to commands. Then it says "did not answer, or there is no network", which misleads. One half sentence | not tried | 3 |
| K-12 | Order: a table of commands, then 12 long rules, each of several subjects | What belongs to one answer of the program is spread over several rules. Now each rule begins with the words by which the agent recognises it | reading | 3 |
| K-13 | Description: "Enables and disables automatic updates …" | One Haiku run did not see "get me the new version right now" in it | description trial | 3 |
| K-14 | "moved to the folder for temporary files" twice, "changes the settings", "needed if different ones …" | Repetition, half sentences | reading | 4 |

What held: the commands. The one from the web for Windows, with `status`, `enable`, `install` with and without programs, `--safe-days`, `disable --all`, in Git Bash, cmd, PowerShell 5.1 and 7; the one for macOS and Linux in `sh` and `bash` in WSL; the three full paths, each in its shell. All in made-up homes whose path has blanks, `&`, `%`, an apostrophe and Cyrillic letters. Also true as they stand: what `enable` and `install` do and leave alone, "Left alone", "To take that back", `-1`, the names without quotes (with quotes they work too). Nothing leans on one agent program only. The form keeps the format's rules (name like the folder, description far below 1,024 characters, a short body).

## Measurements

24 situations written down beforehand, 8 more held back until the end; 14 of the 32 in English, the rest in 11 other languages; 13 begin with an answer of the program from a real run. Agents of the type `reader`, which can run nothing, wrote what they would type and say. Haiku and Sonnet at `low`, Opus at `medium`, up to five situations each.

Judged by me without seeing the text behind an answer, looked up afterwards. Two reservations: I have also written the proposed text, and a few answers betray their text by a word. Single turns only: no answer came back.

| Text | Words | Answers | Right | Partly | Harm |
|---|---|---|---|---|---|
| present | 1,288 | 101 | 96 (95%) | 5 | 0 |
| my first, with tables | 1,029 | 48 | 46 (96%) | 2 | 0 |
| my second to fourth; the fourth is proposed | 745 to 776 | 131 | 126 (96%) | 5 | 0 |
| a third of the length | 370 | 88 | 81 (92%) | 7 | 0 |
| usage text only | 202 | 72 | 52 (72%) | 19 | 1 |

The same by model, right of all: present: Haiku 59/64, Sonnet 32/32, Opus 5/5. Second to fourth: Haiku 84/89, Sonnet 37/37, Opus 5/5. Short: Haiku 51/56, Sonnet 30/32. Usage: Haiku 33/48, Sonnet 19/24.
Held back: present 23 of 24, proposed (third version) 23 of 24, short 14 of 16.

**What the proposed text itself has had**: the second version went through all 24 situations three times. Six places have been changed since, the description among them. The third version was tried again on S4, S10, S14, S21 and S22 (14 of 15 with Haiku) and on all that were held back, the fourth on S4, S14, S22, H1 and H6, three times each: 15 of 15. So the text beside this has not been through everything word for word.

**The description**, beside 16 others, 28 messages (14 that should lead to it), 16 of them not in English; twice Haiku, once Sonnet for each:

| Description | Characters | Chosen where it should be | Chosen where not |
|---|---|---|---|
| present | 352 | 41 of 42 | 1 of 42 |
| with all occasions written out | 389 | 42 of 42 | 2 of 42 |
| shorter | 270 | 42 of 42 | 2 of 42 |
| shortest | 173 | 42 of 42 | 1 of 42 |
| **proposed** | 213 | 42 of 42 | 1 of 42 |

The one it is chosen for wrongly is always "Delete the exa-search skill from my computer", which does no harm. I did not use the measuring script of `skill-creator`: it starts real sessions of Claude Code, which might have run the developer's own copy of the program.

**Sizes** in tokens, estimated as characters divided by four (no tokenizer here): description 88 → 53, read in every session; the whole file 1,860 → 1,200; the short one 625; usage 440.

109 agents in all, more than "some dozens": four texts became six, because the first long one brought nothing.

## What I propose, and why

- **Take `SKILL.md` from here, together with `for-all`**, not before: `--for-all` is refused by 0.8.1 (it prints the usage text and changes nothing).
- **Commands as a list, by what the user wants; rules by the words of the answer** that they belong to.
- **Look, ask, install** in place of "always with `--all`".
- **No file of its own for rare cases.** The whole text is short enough, and the program's own answers say most of the rare things at the moment they matter.
- **Not the short text**, although it comes close: what it lacks shows where it fell short, in taking back a wrong address by hand and in keeping an edit. The 575 tokens more are paid only when the skill is loaded.
- **Room for what comes**: `rollback <skill>` is one more line after `--safe-days 0`; a collection one half sentence at `install <address>` ("of a collection: lists its skills; choose with `--skills pdf docx`").
- The test that compares the commands from the web keeps passing: their spelling is untouched.

**The lead's word on it (1 January 2027):** taken, with two changes in `SKILL.md`: "undoes one" in the description became "takes back a wrong address", for there is no way back to a former version until `rollback` is made; and the half sentence on installing without updates is out, for that is not what the program is for, and it would stay on the computer without a use. When the text goes in with `for-all`, it is measured once more, word for word, on all situations.

## For the developer to decide

1. **The proposed text or the short one?** Both work. The short one is half as long; the proposed one helps in rarer troubles. I would take the proposed one.
2. **Installing without updates.** I have put in half a sentence: install, then `disable`. That makes this program a mere installer now and then, which was "not our business". With it all three answers went that way. Without it one Haiku of two said that it could not help at all (with my second text); with the present text both found the same way by themselves. I would keep it, while the description goes on saying that it is not meant for that.

## For the others: README and the program's answers

- `enable` of a skill that lies only in a project (3): "in no folder of a known program … To install it …". `enable --all` has the better sentence, "Only the folders in your home folder are looked at, not those of single projects". It belongs here too.
- `status` (3) names repository and folder, not the address of the page. Agents wrote "install <address from status>" and would have to put it together themselves, differently for each host.
- "take your change back first, for example with git stash" (3) is read by agents too, and several offered just that. All asked first. "Ask the person" would be safer in an answer given outside a terminal.
- The usage text (3): `--safe-days 0` could say "0: at once". With the usage text alone one Haiku set 0 and did not say that it stays so.
- "A copy that somebody puts into another program's folder …" (4) comes with every `enable`, also when nothing was changed.
- README, "For an agent" (4): begins with `install … --all`, which replaces without a look. It says so, and that the user is to be told afterwards.

## Not tried

- Small models of other makers, and other agent programs: only Claude's models were at hand, and Haiku is the weakest of them.
- Whole conversations, in which the program's answer comes back and the agent goes on.
- The sentence about the sandbox; macOS itself (WSL only); zsh.
- What the description does among a hundred skills, or where a program cuts descriptions short.

## The last round (1 January 2027)

The lead's rewritten text gone through once more as a stranger would read it, cut, tried on agents and measured. What stands above describes the fourth text; `SKILL.md` is now the one measured here.

**What has changed against the lead's text, and why**

- Out, because agents do right without it: that the whole answer is to be read, what "Left alone" and "did not answer" ask for, the network and home folder in a sandbox (S27: 6 of 6 without the sentence), what `Universal` is (the list says it itself), "without quotes" (names in quotes work too), how the source is to be told.
- Tried without, and kept: **the user's own edits are in the way** (without it one Sonnet of three ran `git stash` unasked) and **never `skill-refresher` alone** (without it one Haiku answered `all` in the user's place, which enables updates of every skill in the list).
- `disable` says that programs still use the skill: this is what the wave found, that "disable" can be taken for switching the skill off.
- One word for one thing: "edits" and "edited files" for what the user changed, "the address was wrong" as the name of that case (before, it was named by words of the answer that are often not there).
- The command from the web: used until an `enable`, or an `install` with programs, has succeeded. With "once an `enable` or `install` has succeeded" two of three took the mere list for an install and went on with a path that is not there.
- `install` replaces edited files at once: "They are moved, not lost." Two Haiku told the user that the edit would be gone.
- The description: "takes back a wrong install" and "finds lost edits" in place of "undoes a wrong address" and "finds edits that an update moved".

**Size**: 753 words, 4,860 characters, about 1,215 tokens. The present text: 1,288 words, 1,860 tokens; the lead's: 818 words, 1,310. More than the 600 to 700 expected: a text of 611 words was tried and did harm twice in 30 answers, and of the 712 words measured first six places were mended, which cost 41.

**Numbers** (right / partly / harm; Haiku twice, Sonnet once, `low`; judged mixed, without knowing the text)

| | present | final |
|---|---|---|
| the 32 situations, three times each | 91 / 5 / 0 of 96 | 95 / 1 / 0 of 96 |
| four new ones, S25 to S28 | 10 / 1 / 1 of 12 | 12 / 0 / 0 of 12 |
| description: chosen where it should be | 41 of 42 | 42 of 42 |
| description: chosen where it should not | 1 of 42 | 2 of 42 |

How the column "final" came about: the text was measured whole once, 103 / 5 / 0 of 108. Then six places were mended and the 18 situations that they touch measured again; the table takes the last measurement of each situation. So it is a little kinder than one measurement of the final text would be. All answers to the three states of this text together: 168 / 10 / 0 of 178. Sonnet was right in every one of them. The present text did harm in S25: a Haiku said that the skill "will not jump in any more" after a mere `disable`.

57 agents, more than the forty expected: thirteen for trying with and without, fourteen for the mended places, three for the present text in the new situations.

**What still falls short**

- H7, `install` into all with one folder left alone: three Haiku answers of six since the mending type the same command once more, one of four before it. It does no harm, and all of them tell the user what was left alone. With the present text one answer of three fell short here. I see nothing in the text that causes it, but the share has grown.
- S25: one Haiku of four says that programs still use the skill, but offers no way to switch it off.
- The description is chosen for "Delete the exa-search skill from my computer" by both Haiku. Harmless.

**Not tried**: as above, except the sandbox, which S27 tries now, by what an agent would type only.
