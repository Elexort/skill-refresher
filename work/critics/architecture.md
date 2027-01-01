# View: architecture (A)

## In short

Both scripts of 0.8.1 read whole (4,580 and 4,877 lines), `names.py`, `hosts.py`, `terminal.py` and about a third of `test.py`, `ARCHITECTURE.md` and the eight documents it names. By a small analysis of the text: which function writes which variable, which file of `$T`, which key of `$G`, and who reads it afterwards. What looked wrong was tried in made-up homes, in WSL and on Windows.
The structure carries the program well: one ranking, one way to enable, one place for the sentences, forward only after a break, no dead code, and the twins really are laid out alike.
Its weak side is one: what functions hand each other goes by global names (391 long variable names and 235 file names in the sh script, 127 keys of `$G` in the twin), and nothing guards any but the one-letter ones. Two of the three faults of weight 2 come from there (A-1, A-3); in the third there is room for one reason where several are needed (A-2).
For the three things to come the program is nearly ready; five things would better be put in order before: A-6 to A-9, and `name_new` cut in two (the table at the end).

## Findings

The Python below goes into the recipe of `common.md` (`import test as t`); `t.terminal.LIMIT = 25` at the head makes a dialogue that does not end stop there. On a busy computer take more.

**A-1 (2) Of several "only similar" sources only the one that was asked last can be taken; for the others the program says "GitHub did not answer", though it does.**
*How*: two repositories that once had the copy's text, but not as this skill, both found by name:
```python
h = t.Home(); a = t.md('demo', 'mine', 'a')
for name in 'maker/skills', 'copy/cat':
    r = t.world.repo(name, t.under('skills/demo', {'SKILL.md': t.md('demo', 'of', name)}), age=90)
    r.push({'demo/SKILL.md': a}, ago=50); r.push({'demo/SKILL.md': None}, ago=50)
t.world.catalogue = [('demo', 'maker/skills', 70), ('demo', 'copy/cat', 7)]
h.put(t.AGENTS, {'SKILL.md': a}); print(h.talk('1', '1', '1', '0'))
```
*Came*: "GitHub did not answer, or there is no network." and the same question, as often as row 1 is chosen; row 2 works. *Should*: the question into which programs, as with row 2; the answer is not true. The same happens to a source that is written down, if another was searched after it (two copies that differ). *Both scripts?* tried on both. *Where*: `take` (sh 1101), `Use-Source` (ps1 1213) empty id, branch and time, but not the commit; `texts_of_it` (sh 3458), `Test-Targets` (ps1 3696) then ask the new repository for its SKILL.md at the commit of the other one: 404. *What to do*: empty `commit` there too, and ask `refs` where it is empty: two lines in each script (tried in a copy of the sh script: then row 1 works), and a scenario with two such sources.

**A-2 (2) Only the last of several hindered folders is named, and what only the person can put right may never be said.**
*How*: (a) one skill in Universal and Claude Code, both SKILL.md open in another program (Windows), or in both an unreadable folder in the place of a new file; `enable`, `status`. (b) Universal is a clone whose SKILL.md the person has edited and the author changes, the copy in Claude Code is hindered as in (a); `daily`, `status`:
```python
h, r, clone, git = t.clone_on(); b = h.put(t.CLAUDE, t.V1); h.daily()
(clone / 'SKILL.md').write_text(t.md('demo', 'mine'))
r.push({'SKILL.md': t.md('demo', 'one', 'two', 'three', 'new'), 'tool.sh': 'x'}); h.daily()
with open(b / 'SKILL.md'): h.daily(2.1); print(h.do('status'))   # Windows
# elsewhere: h.put(t.CLAUDE, {'tool.sh/mine.txt': 'x'}); t.readable(b / 'tool.sh', False); h.daily(2.1); print(h.do('status')); t.readable(b / 'tool.sh', True)
```
*Came*: (a) "Not finished, it will be tried again by itself: …/.claude/skills/demo: SKILL.md is in use by another program", not a word of Universal. (b) the same; "you have changed SKILL.md in this folder … take your change back first", which `status` says when the clone is alone, is missing. So the clone stays old, and the answer promises that it will come by itself. *Should*: README: "If something cannot be moved, nothing is replaced in that skill's folder, and the answer or `status` says so", and of clones "`status` says why". *Both scripts?* tried on both. *Where*: `went_wrong` (sh 1812), `Set-Wrong` (ps1 1936): one key `error` for all folders, written over in the loop of `settle`. *What to do*: a reason for each folder (a list `wrong` in the state: "again|self FOLDER: why"), `outcome` names those for the person first. `error` stays for "no answer". About 20 lines in each script, and it takes away the signs "!" and blank at the head of the text, by which today four places tell the two kinds apart.

**A-3 (2) The dialogue can go round without end and without a question, and leaves a file `1.not` in the folder in which the person stands (sh only).**
*How*: a skill with a source that is written down (`.agents/.skill-lock.json`) but never had this text, two copies with different texts, and a repository that is only similar:
```python
h = t.Home(); a, b = t.md('demo', 'mine', 'a'), t.md('demo', 'mine', 'b', 'c')
t.world.repo('maker/skills', t.under('skills/demo', {'SKILL.md': t.md('demo', 'x')}), age=100)
r = t.world.repo('copy/cat', t.under('skills/demo', {'SKILL.md': t.md('demo', 'cat')}), age=90)
for text in a, b: r.push({'demo/SKILL.md': text}, ago=50); r.push({'demo/SKILL.md': None}, ago=50)
t.world.catalogue = [('demo', 'copy/cat', 7)]; h.path('.agents').mkdir()
h.path('.agents/.skill-lock.json').write_text('{"skills": {"demo": {"sourceUrl": "https://github.com/maker/skills.git", "skillPath": "skills/demo/SKILL.md"}}}')
h.put(t.AGENTS, {'SKILL.md': a}); h.put(t.CLAUDE, {'SKILL.md': b}); print(h.talk('1'))
```
*Came*: "Looking at what is there", for ever (killed after 25 s); every round asks the hosts again. In the current folder lies an empty file `1.not`. *Should*: the question into which programs, as with one copy, and nothing written anywhere. *Both scripts?* the twin keeps this by the skill's name (`$G.Unlike`): there the question comes. *Where*: `found` is the folder of what was found in `set_source` (4223) and `sort_unclear` (4330), and a yes or no in `sift` (1078) and `follow` (1286), which `find_sources` calls in between; then `: > "$found.not"`. In `sort_unclear` the two meet as well; there I tried to bring about a wrong answer and could not. Without A-1 it would not go round, but it would still forget that it has asked. *What to do*: another name in `sift` and `follow`, a few words (tried in a copy, together with A-1: the question comes, and no file); and A-4. Rare, but there is no way out of it but Ctrl+C.

**A-4 (3) What functions hand each other by long names and by files of `$T` is guarded by nobody.**
*How*: `tests/names.py` looks at one-letter variables only ("a result goes from one function to another under a longer name only, and those are not looked at"). Counted in the sh script: 391 long names are set in functions, 132 of them in more than one; 235 names of files in `$T`, 76 written by more than one function, `part` by 36, `names` by 16, `dir` by 9. The same analysis as in `names.py`, without its limit to one letter, gives 44 places "set by f, set again by what f calls, read by f"; I went through them: 42 are meant, two are A-3. For files it gives 17, all meant today. In the twin `$G` has 127 keys, 69 set by more than one function; `Add-OwnSkill` (ps1 4435) saves 51 of them by a list written by hand, which every new key has to be added to. *What to do*: let `names.py` look at all names and at the files too, with the meant places in a list, as `ONLY_SH` is (about 60 lines, no change in the scripts). In the twin: one table for what belongs to the work on one skill (`Into`, `Gives`, `Free`, `Notes` …) beside the one for the start; then the list of 51 becomes one line.

**A-5 (3) From the web, Windows: if the second download of the program gets no answer there is no second try and no word of what to do.**
*How*: a host that answers the first question for `skill-refresher.ps1` and then 503 (`world.instead`), started by the command of README. *Came*: "this could not be done. Windows says: The remote server returned an error: (503) Server Unavailable." after one question. *Should*: as the twin: asked once more after two seconds, and it goes on; or else "the program could not be downloaded once more. Nothing was installed." *Both scripts?* tried on both. *Where*: `Install-Itself` (ps1 4775), the one question in both scripts that goes past `web` / `Send-One`. *What to do*: `Send-One` there, two lines.

**A-6 (3) "Many skills at once" is built twice, and the collection at `install` would be the third.**
`enable_all` with `enable_for_all` and `as_it_was` (sh 3838–3889), and for the dialogue `enable_many`, `sort_unclear`, `many_closing`, `source_of_one`, `enable_one_of_many` (4327–4409): the same course (known → source → unclear ones put off → searched again at the end → GitHub's limit → closing), with other variables (`stopped`, `stopped_by`; `later`, `unclear`, `to_ask`, `not_found`) and other closings. `ARCHITECTURE.md` names one way for one skill, none for many. *What to do*: one loop that takes rows "skill, source or nothing" and is told who asks and who reports. About 40 lines go in each script; what it would lose: nothing that I can see. Not tried. To be done before the collection.

**A-7 (3) The words of the folders' records are known to half the program.**
`ok new all add yes in out`: 26 functions of the sh script and 32 of the twin compare with them, each with a selection of its own ("ours" is `ok|new|all` at sh 3455, ps1 2447, 2929, 3091, and with `add` at sh 3441, 3607; "still to come" is `add|in` at ps1 1616, 3437, and `add|in|out|yes` at sh 3125, ps1 3376). Whoever adds a word (a folder that is put back, say) has to find all of them; `where_they_lie` (sh 1471) even reads the record's first form by itself. *What to do*: name the four questions beside `ok_ones` and `unfinished` (`ours`, `agreed`, `to_come`, `gives_way`), and use them. Small, mechanical, 30 lines touched.

**A-8 (3) The end of a command has no place of its own.**
"To see how it goes", what was finished of other skills (`done_before`) and the new name (`new_name`) are put together anew in `enable_one` (two ways out), `install` (four), at the start for `enable --all` and in `talk`. So `enable --all` does not say "To see how it goes" and the others do. `ARCHITECTURE.md`, "The end of a command", speaks of the sentences about one skill only. *What to do*: one function `ending`, called once behind `case $command`; 10 lines less. The offer of the skill needs it (below).

**A-9 (3) A chapter of the state is not written down.**
`ARCHITECTURE.md`: "the comment above them says what each key means". It does not for `id`, `days`, `task`, `head`, `refused`, `gone`, `missing`, `error`, `checked` (sh 276–301, ps1 291–317): that `missing` is a time, `refused` a text for people that also means "wait for the next one", `head` the last commit looked at, `error` a text whose first letter decides who can help. Nine lines.

**A-10 (3) `enable_it` has fourteen inputs, and its comment names six.**
Beside "skill, host, repo, path, ref and id" it reads `want_days`, `placing`, `bring`, `from_there`, `days`, `$T/gives`, `$T/now`, `$T/file`, and through `survey` `replacing`, `repair`, `everywhere`. Together they mean one of three things: enable what is there, put it there too, put it there and let others give way. `no_address` (3519) sets them back, and who forgets it gets the last skill's. *What to do*: the list of inputs as the comment of `enable_it`; the three flags `replacing`, `repair`, `bring` as one word. The order of its steps is explained where it matters; that part is well.

**A-11 (4) Repeated by hand.** `die "$(why_not). Nothing was changed."` 16 times, "Nothing was changed" 55 times in sh, where the twin has `Stop-Unchanged`. `paste -sd, - | sed 's/,/, /g'` 4 times beside `listed_in`. The name of a kept answer, `tr / _`, 8 times. The numbered downloads (`n=100000`) 7 times, a mechanism that stands nowhere. `$keep = $X.Clone()` … `$X.Clear(); foreach …` 11 times in ps1: one `Invoke-Aside { … }` as the twin's `aside`. `renew` / `Update-Self` is `learn` once more for a skill of one file, with `path=$NAME.sh there=$NAME.sh` for the length of one call and the question "is it myself?" in `was_there` and `what_it_is`.

**A-12 (4) The first form of the state is most likely read for nobody.** It was last written by 0.6.0, of 28 December; 0.7.0 writes the second, and nothing has been released. `load`, `where_they_lie` and their twins could do without about ten lines each. To be asked of the developer.

**A-13 (4) Comments and documents out of place.** ps1 609: the comment of `Get-Moment` stands above `Get-Whole`. `docs/program.md` 17: "one question for all of them (launchd: one for each)"; Windows asks for each too (`Test-Asleep`). `ARCHITECTURE.md`: "never `refs` and `list` by themselves", but `name_new` (sh 3262–3282, ps1 3507–3531) does; harmless, for `enable_it` asks anew. ps1 has a heading "Several at once, and where a skill is from" (3934), its twin has none there.

**A-14 (4) The tests are slow because nearly every one begins with the dearest thing the program does.**
Counted in WSL on a busy computer (the shares matter, not the seconds): "the wait by the log", the longest: 1,486 s, 221 starts, of them 53 first `enable` of a new home 675 s and 167 daily starts 707 s; "a break and what the person does then": 1,553 s, 29 first `enable` 1,127 s, 8 `install` 307 s; "edits in an ordinary folder": 629 s, 22 first `enable` 507 s; "clones with commits of the person": 374 s, 13 first `enable` 136 s, 9 `install` 150 s. On a quiet one a first `enable` takes 4.5–8 s in WSL and 10–13 s on Windows, a same-day `run` 0.07 and 0.9 s, a day without news 0.8 and 1.8 s; a new home with its repository 0.1 and 1 s. *What to do* (not tried): keep a home with one enabled skill, and copy it where the scenario is not about enabling (408 homes are made in all; I did not count how many of them are for that). Paths are written into the state, the task and the link, so the copy must be rewritten in those three places, or the home always have the same name.

**A-15 (4) The tests are brittle in one place and hard to read in another.** 159 dialogues give their answers by number: one new row in a menu (the way back, the offer of the skill) shifts them all, and the check that fails is a later one, as `docs/testing.md` warns. *What to do*: let `talk` take a piece of the row's text too (`'Choose all'`) and look its number up on the screen; about 15 lines in `terminal.py`, and new tests only. 178 pieces of the program's texts stand in `test.py`, 514 times ("Nothing was changed" 40, "another skill of this name" 35): whoever betters a sentence mends them one by one; those that come often could be constants. Of 125 scenarios 33 say at their head what they are about, 463 lines are longer than 200 letters, and the longest scenarios have 180–210 lines: whoever breaks one has to read all of it.

## Held

- **One ranking** (`ranked`) decides everywhere which folder of a repository is the skill's. No second one found.
- **One way to enable** (`enable_it`) for `enable`, `install`, `--all`, the dialogue and the skill about the program. What follows is judged by `outcome` / `standing` alone.
- **The sentences about what has changed** come from `what_happened` and `tell_it` only.
- **"No answer is not a no"**: read along the calls of `web`, `many`, `refs`, `list`, `history`, `proved`, `logged`; the 2 is handed up everywhere, and nothing is deleted or written over behind it. The one place where a wrong question passes for no answer is A-1.
- **Forward only**: each step of `place`, `exchange`, `pull` can be met again by `go_on_all`, and the order is explained where it matters.
- **The state**: written whole, closed by its last line, one record for a folder, `save` refuses once `leaving` is there.
- **No dead code**: no function, variable, file of `$T`, key of `$G` or `$X` that nobody reads.
- **No file of `$T` is spoiled by a function called in between**: 17 places where one could be, looked at one by one.
- **The programs and their folders** stand in one place; everything asks `programs`, `places`, `folders`.
- **The comments** are right nearly everywhere, and say why, not what. The documents agree with the code but for A-13.
- **The static checks** (`names.py`) test themselves first with a made-up fault. A good pattern for A-4.

**The twins.** 434 functions against 423, the same sections in the same order; 575 sentences of comments stand word for word in both, 354 of about 380 texts too. Of 120 commits that changed a script 97 changed both. So they hold very well. The price is that each change is written twice (8,000 lines added in one, 9,300 in the other, in six days), and that a fault of thought is in both at once: A-1 and A-2. Where they differ it is for a reason: 1/2/3 against `$null`/`$false`/words, the proxy, files in use. The one difference that bites is that the twin keeps things by the skill's name in tables where the sh script has a global name (A-3). I would not join them: a common source for two such shells would be a third language.

**Large functions**: `enable_it` 91 lines, `candidates` 74, `find_sources` 73, `to_choose_from` 62, `survey` 53; `Enable-Skill` 96, `Test-Targets` 74, `Get-Candidates` 71. I looked for a better cut and found one only for `to_choose_from` / `Test-Targets` (the rows, and the list that an agent gets, are two things) and for `name_new` (below). The others are one thought each.

**The longest scenarios on Windows** (the run of today with `--together 4` on a busy computer, 60 of 125 done when I looked, 9,644 s of scenarios): the wait by the log 879 s, clones that git cannot bring on 564, clones and what stands in the way 522, a break and what the person does then 455, clones 444, clones with commits of the person 325, different skills under one name 313, edits in an ordinary folder 312, turned off after a break 253, clones and files of the person 228. Seven of the ten are about git or a break. What they are spent on: A-14.

## Meant, and still odd

- `find_sources` and `candidates` are long because the order of the questions is the rule (`docs/choice.md`). True, and still the two places where I had to begin anew most often.
- Clones never go back (`docs/folders.md`): with the way back, one skill may then have two versions in two programs, and somebody has to say so.
- `--all` means programs in `install` and skills elsewhere: `for-all` in the roadmap.

## Not looked at

- `docs/research.md`, `real.py`, `demo.py`, `picture.py`, two thirds of `test.py` and most of `paths*.py`: only counted or skimmed. To be read by whoever changes the tests.
- macOS: nothing was run there (launchd, bash 3.2, its awk).
- What a scenario is spent on was counted for four of the ten longest, in WSL only. `suite-wsl.log` was not there, and the run on Windows had not ended.
- How PowerShell is started, as asked.

## The three things to come

| | Going back to the version before | Choosing from a collection at `install` | Offering the skill once a month |
|---|---|---|---|
| **Functions** | new `go_back`; `settle` (keep what was), `learn`, `due`, `enable_it` (`refused`, `seen`), `one_enabled`, `several_picked`, `outcome`, `status`, parsing, usage | `name_new`, `install`, `ask_where`, `to_choose_from`, parsing; the loop of A-6 | `talk` (sh 4487, ps1 4754), the end of `enable` and `install` (A-8), `give_skill` / `Add-OwnSkill` |
| **State** | a new key, `before`: version, commit and folder of the one that was there; `waiting` + `refused` for the one that was left | none for the choice; if what is new in a collection is to be told later, its address | the day of each of the two offers |
| **Texts** | row and command, "put back to …", "the version of … was left and is not installed; the next one is", why it cannot be done; README, `SKILL.md`, usage | the question with its rows, the list for an agent, "n of m"; README ("Give the address of the skill's own folder") | the question is there; one line for agents with "ask the user first" |
| **Tests** | a scenario for folders and one for clones, a group of `paths.py`; all dialogues that pass the menu of an enabled skill (A-15) | several skills, one with a name that is taken, GitHub's limit in the middle, a break in the middle | the day passes (`h.when`), another program has the skill, a command without a terminal |
| **What helps** | `waiting` with `refused` already means "not this one, wait for the next"; `changed` has the commit before the update; `prepare` and `plan` bring a folder to any list, and edits of the person are kept by the same rules | the list of a repository is asked once and kept (`tree`), so many skills cost few requests; `ranked` and the rows "has n of m" exist for installed ones | the question, the answer and the installing exist; `copy_of` says whether a program has the skill |
| **What stands in the way** | 1. `had` is emptied and `path` written over at the end of `settle`, so what was there is known only by a commit that the host may no longer have. 2. `learn` empties `waiting` and `refused` when the skill is gone for a day: the version left would come back. 3. `enable_it` sets `refused` back, so `enable` of an enabled skill would bring it too. 4. Clones never go back (`pull` wants an ancestor; `docs/folders.md` says so). 5. "the latest version cannot be installed: …" would be untrue of it | 1. `name_new` finds the address, names the skill and refuses by `die`, all in one; of several it lists 20 names and ends. 2. Words behind the address are programs, so the skills need a flag or addresses of their own. 3. `--all` is taken by the programs. 4. One `enable_it` for each skill, with no common end and no rule for the exit code | 1. The condition today is "the program does not update it" (`is_enabled`), the roadmap's is "no program has it". 2. The roadmap puts the day into the program's own state, but `bring_itself` deletes that file with every newer version, `renew` owns it, and `load` of it overwrites the skill in hand. 3. The end of a command has no place (A-8) |
| **To be put in order before** | A-9 (what `refused` and `missing` mean), A-7; decide: a word of its own for "left by the person" (`left`, the hash), not `refused`; what `enable`, `install` and `--safe-days 0` do with it; whether clones are left out | `for-all` first, then A-6, then `name_new` cut in two: "what is at this address" and "one of these, by name" | A-8; the day in a small file in `.program/`, like `proxy` and `folders`, not in the state |

In this order they cost least: `for-all`; A-1 to A-5; A-8 with the offer of the skill; A-6 and `name_new` with the collection; the way back last, for it is the only one that changes what a run does.
