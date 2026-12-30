# A fresh look at the code of skill-refresher

Lines are those of `feb0b1b`, "123" in the sh script, "ps 123" in its twin. Counted means: by a script over these two files; what is guessed says "estimate".

1. The skeleton is right: state, hosts, search, folders, update, commands, dialogue, one after another, the same in both scripts. Nothing calls for a new design, and no function is dead.
2. What makes the scripts hard is not their size but one decision: what gives way is deleted, not kept, "so it must be certain". Being certain costs 133 lines in sh and 149 in ps1, and most of the hard questions about clones and edited copies.
3. The second driver is that a folder which gives way is filled in its place, file by file. Built beside it and moved in by one rename, it would leave three clear states after a kill, not one for each file.
4. The dialogue (448 / 462 lines) and the search for the source (430 / 440) are the two largest capabilities. Both are worth it: they are what the program is for.
5. First to be looked at by the developer: what the program does with somebody else's skill (182 / 195), what a killed command left (92 / 94), edited copies of old versions (75 / 79), broken-off checkouts of clones (54 / 55).
6. In sh the danger is variables without a scope, not the length of the file: I found one fault of this kind (`all_read`, 1585, below). A check of 20 lines finds it and nothing else.
7. "No answer" is 1 in 22 functions of the sh script and 2 in 19. The project's most important rule hangs on a number that changes from function to function.
8. The twins have not drifted: of 38 commits 36 changed both, of 216 texts for people 187 are word for word the same. The price is that everything is done twice, not that it differs.
9. Sources in parts: yes, but last and as plain joining. They make reading and comparing cheaper; they cure neither of the faults in 6 and 7.
10. Order: decide what goes; small guards; one form for "no answer" and for rows; one way to find a folder in a repository; replace by rename; split the three largest functions; parts.

## 1. The structure

**It suits the program.** One pass from the state to the hosts to the folders, and every command goes through the same `learn`, `look`, `first_look`, `settle`. The size at a start is no matter: only parsing the sh script
takes 0.37 to 0.42 s in Git Bash with the start of the process, 0.33 s before 0.6.0; PowerShell parses its twin in 85 to 114 ms, before in 22 to 64 (measured, busy computer).

**Where it doubled** (counted: lines of functions that `main` does not have; some belong to two): dialogue 369, clones 182, which version a copy is 143, what gives way 130, programs by name 93, after a kill 73, the name in
the terminal 69, edited old copies 59. The search has hardly grown (35).

**The same job in several ways**

- *Which folder of a repository is meant*: `where` (591), `moved` (1277) and `find_given` (2364), each with its own ranking in awk, and `by_name` behind each. They do not agree: of several equally good folders `where` takes the one with the
  shortest path (most who call it prove it afterwards), `moved` takes none, as ARCHITECTURE promises for a moved skill. Whoever merges them has to decide this first.
- *Is this text like that one*: `alike` (1221) wants more than half of **our** last text in the folder's; `like_what` (2637) more than half of the **version's**, and takes the best. Two rules that README describes as one.
- *The history of a SKILL.md* is read by `proved` into `past.*`, and again from the start by `older_ones` / `read_all` (2600, 2622) into `past.like`. One store with "read on to the end" would do for both.
- *What a folder may have* is said in six ways: the word in `dir`, `old`, `base` with `base_files`, `own`, `yes`, `way`. The state had 4 lists before 0.6.0 and has 9 now.
- *Somebody else's copy*: a yes in the dialogue puts files in and keeps the rest (`agree`, `yes`); an address replaces the folder (`survey`, `yields`, `way`). Two policies, two sets of marks, two ways to end.
- *Coming to an end after a kill* is decided in `settle`, `overtaken` (1324), `see_out` (1714), `aside_again` (2866), `put_back` (2872), `finish` (2901), `remove` (2838), and for git in `take_back`.
- *Turning on many*: `add_all` (2797) and `many_on` with its three helpers (3215 to 3265).
- *Rows about one folder* are taken out of a list by hand-written awk: the pattern that strips the leading words stands at 30 places, `mv "$T/part"` onto a list at 28. In ps1 it is one `Where-Object`.

**One change forces others**

- A new list in the state: `LISTS`, `load`, `save`, `survey`'s copying, `change_source`, `put_back`; in ps1 also `Read-State`, `Save-State` and the long list of names at ps 3252.
- A message: `set_source` (3168) picks its next hint by words in the text of `$wrong`; `turn_on` (2122, ps 2340) looks for `no SKILL.md`; `standing` (2239, ps 2445) looks for `NOT_AS` in what is to be said. Whether a failure is tried again
  is told by a "!" or a blank before the reason. Somebody who only improves a sentence changes what the program does.

**Functions that do several jobs**: `turn_on` (70 lines; `Enable-Skill` 71): lock, change of source, wishes, repair of the state, identity of the repository, refusals, download, base, save, scheduler, PATH, update, report. `survey` (55;
`Test-Targets` 76): what lies there, whose it is, what may go, what is said. `what_it_has` (50; `Find-Base` 53) is long because its job is; it needs a record rather than a split.

**Hard to understand without having been there**

- Fourteen modes that are global variables: `replacing`, `repair`, `everywhere`, `adding`, `judging`, `careful`, `fresh`, `from_there`, `was_on`, `bare`, `only_like`, `patient`, `looks_again`, `all_meant`. `replacing` ("an address was given")
  changes the meaning of a dozen functions. `judging` (1181, 2545; ps 1277, 2732) is set and never read.
- 191 names of temporary files serve as variables, 109 of them in more than one function; `$T/part` is written by 40.

**Faults found on the way** (by reading; the first also tried on the function alone, with stand-ins for what it calls)

- `author_ever` (1585, 1586), sh only: `all_read` remembers that the older folders of a skill were read, is set **before** the host has answered, and is never cleared. `run` tries three times in one process. If the host fails there at the first
  attempt, the second says "the author never had it": an old file of the author counts as the person's edit. ps1 has it in a record that is new for each call (ps 1655). "No answer" becomes a "no", which the rule forbids. Clear it in `what_it_has`.
- `remove` (2841): without the lock after 15 s the sh script goes on and finishes or deletes; ps1 does so only with the lock (ps 3000 to 3006). I have not tried what comes of it; one of them is wrong.

**Well made; leave it alone**: the layer of the hosts (304 to 430: `many`, `moment`, `no_repository`, `list`), where the differences between three hosts take 45 lines; the choice of the source with `docs/choice.md`; `settle`, which writes the version
down before it moves the first file; `plan` as the only table of what is done with a file; `question` / `row` / `reply`; `say` / `show` / `how`; `hold` / `release`; the scheduler; comments that give the reason. They are a fifth of the bytes and earn it.

## 2. What each capability costs

**How counted.** The first number: the lines of the functions that exist only for the capability (a graph of who calls whom, checked by eye). The second: other lines that name one of them, its lists or its flags, found by patterns and cleaned by eye.
So the sum is what has to be touched, not what would vanish: about a third of the second number would only become shorter (estimate). Rows overlap; all together they are 1,967 of 3,410 and 2,044 of 3,612 lines. "In" means part of the row named.

| Capability or rare case | sh | ps1 | How often a user meets it | At the worst without it | What would go from README |
|---|---|---|---|---|---|
| A. The dialogue | 422+26 = **448** | 442+20 = **462** | every person who sets it up by hand; how many leave it to an agent: not known | they have to learn commands and compare sources themselves | "Shows your skills and turns updates on and off" |
| B. In A: several skills chosen at once | 79+7 = **86** | 85+7 = **92** | not known; most first starts with more than one skill (estimate) | one skill after another, or `add-all` | nothing |
| C. In A: an address pasted for a source | 29+9 = **38** | 38+7 = **45** | when the search finds nobody or the wrong one: not known | they leave the dialogue and type `add` with the address | "or pasted" |
| D. The search and choice of the source | 416+14 = **430** | 424+16 = **440** | copies without a record; `npx skills`, `gh skill` and git leave one. Their share: not known | the person has to find the page | "Tells the author from the copies" |
| E. In D: sources that do not answer | 17+28 = **45** | 20+29 = **49** | "everyday" at Codeberg (`research.md`), but few skills are there | either nothing is chosen that day, or a copy instead of the author | "If one of those that have the skill does not answer …" |
| F. In D: folder, branch or repository made anew | 36+8 = **44** | 34+6 = **40** | 104 of 650 skills changed folder (`research.md`) | the rule was wrong in 11 of 202 cases (`choice.md`) | nothing |
| G. Clones, updated by git | 213+46 = **259** | 244+44 = **288** | common: 71,552 READMEs say "git clone" beside ".claude/skills", 63,360 "npx skills add" (`research.md`) | a clone stays as it is and is named, or becomes a folder and loses its `.git` | "A skill installed by `git clone` is updated by git …", the paragraph |
| H. In G: a checkout that was broken off | 45+9 = **54** | 46+9 = **55** | a kill within the seconds of a checkout; then nearly always (40 of 42 tries, finding 2) | the clone is never updated again; `git checkout .` helps | "Nothing breaks", for clones |
| I. In G: may the clone be deleted? | 50+8 = **58** | 62+8 = **70** | an address given over a clone with work of one's own: not known | commits that are nowhere else are lost | "Not touched …: a folder under git with changes that are not pushed" |
| J. Which version a copy is, and what is edited | 143+6 = **149** | 160+4 = **164** | at every first `add` of a skill that something else installed; the long way only if a file does not fit | the first update takes the edits of before; or files of the old version stay | "When you turn on a skill that something else has installed …" |
| K. Edited copies held against all old versions | 59+16 = **75** | 59+20 = **79** | an old copy, its SKILL.md edited, and an address: not known. 7 of 2,252 skills ship a file made to be edited | another skill, so replaced: a key beside it is lost (finding 19) | "A copy counts as this skill if more than half …", the paragraph |
| L. Another skill of the name gives way as a whole | 130+52 = **182** | 136+59 = **195** | two skills of one name on one computer: not known | "there is another one, delete it first", then the same command again | "**replaced as a whole**", "The answer says what was there before …" |
| M. What a killed command left, ended by the next one | 73+19 = **92** | 75+19 = **94** | "Rare, for it takes two things on one day" (finding 17) | half a skill until the next daily run; for good after `remove` | "Nothing breaks", for a second command on the same day |
| N. Another source for a skill that is on | 42+10 = **52** | 50+8 = **58** | not known | `remove`, then `add`; the wait is set anew | "If it is kept up to date from another source …" |
| O. Naming the files that are not the author's | 33+14 = **47** | 26+11 = **37** | whoever has edited a file | the person does not see why a skill behaves differently | "`status` names the files …" |
| P. A skill that its author has moved | 36+16 = **52** | 47+19 = **66** | 104 of 650 changed folder; of the 600 most installed 15 are under another name now (`research.md`) | its updates stop, and only `status` tells it | "If the author has moved the skill …" |
| Q. Programs called by their names | 101+0 = **101** | 95+0 = **95** | every `install` | a path in place of a name | "Universal Antigravity LM Studio" |
| R. The program's name in the terminal | 74+7 = **81** | 41+17 = **58** | everyone, from the second command on | the full path, which README gives anyway | "From then on you can call it by its name" |
| S. GitLab and Codeberg | 16+29 = **45** | 15+32 = **47** | "few skills are there" (`choice.md`) | their skills are not updated | "GitLab and Codeberg" |
| T. `add-all` | 30+7 = **37** | 35+7 = **42** | agents; people have B | a loop over `add` | the line on `add-all` |

**What the rare cases cost beside lines.** By their titles, of the 47 numbered findings in `work/second-version/paths/findings.md` 16 are about clones and 15 about what follows a kill or a full disk (one is both): 30 of 47 come from
these two.

**I would look at these first**

1. *L with K and I, by the decision under them.* `docs/folders.md`: "What gives way is not kept aside, by the developer's decision (old copies would pile up), so it must be certain before it is deleted". K and I (133 / 149 lines) exist
   for that certainty alone, and so do the cases that are put off and "it is not certain whether …". If the **last** one were kept, one for each folder, until the skill is turned off or for a month, a wrong guess would cost one command instead of a key. The
   median skill is one file of 12 KB (`research.md`), so nothing piles up; an old clone may be large. It would hold the login of a skill for longer, which has to be said. README: "no copy is kept" would become "is kept for a month".
2. *M.* The daily run ends broken-off work in any case. What M adds is the hours until then, if the person gives another command in between. Not all of it can go: `remove` must not leave half a skill for good. Step 5 below makes most of it needless without a promise given up.
3. *H.* Nearly the same is had by "a clone in the middle of a checkout of ours is brought to the commit that is noted in it": the note exists already (`refs/skill-refresher/`). The lines go into telling git's half files from edits made since.
4. *N.* The finest rule (only the former skill's files go, the rest stays) serves people who give a wrong address and then the right one.

**These look dear but are worth it**: D, for a wrong author is the one mistake that turns the program against its user; F, which was measured; J, for every skill that was there before is met by it, and it keeps the promise "Your data stays"; G without H and I, because
clones are as common as `npx skills`; P; S, whose 45 lines are the cheapest breadth in the script (but every rule on silence in E is there because of Codeberg and GitLab).

**Sentences of README that I would change whatever is decided**: "**One tiny file.**": it is 251 and 279 KB. "One file" is true and enough. The paragraph "A copy counts as this skill if more than half …" describes K to people who will never meet it; a line would do: "an
edited copy of an older version is recognised too".

## 3. The form

**What was measured**

| | sh, `main` → now | ps1, `main` → now |
|---|---|---|
| lines; functions | 1,759 → 3,410; 161 → 358 | 1,894 → 3,612; 167 → 351 |
| lines over 150 / 200 / 300 letters | 99 / 17 / 1 → 382 / 121 / 9 | 158 / 43 / 1 → 481 / 183 / 14 |
| the longest line; share of the bytes in lines over 200 | 326 → 456; 3% → 12% | 327 → 523; 7% → 16% |

**Does it hamper models?** Yes, in this order:

1. *Long lines.* One line holds five statements and a comment. An edit has to repeat all of it exactly, a diff shows all of it for one changed word, a search returns it whole, and a fault "in line 2202" is not yet found. This is the cheapest to better, and needs no parts.
2. *No scope in sh.* To change a function one has to know which of some 370 variables the functions it calls write (counted roughly; about 120 are written in one function and read in another). This is what makes reading the whole file necessary.
3. *Size.* A script is some 70,000 to 80,000 tokens (estimate, 3.5 bytes to a token), three or four reads of 25,000 tokens, the most that one call gives, and twice that for a change to both. Whoever reads parts of it misses what is there already: `Test-Before` once stood there twice, and the later one replaced the choice
   of the source in silence (`7d30a8f`). The test that came of it (`no function is there twice`) is the right answer to that.

**Sources in parts?** Better, by a moderate amount. The headings make some twelve parts (`hosts`, `history`, `search`, `choice`, `folders`, `update`, `base`, `git`, `system`, `commands`, `dialogue`, `start`), each once as `.sh` and once as `.ps1` side by side, of 100 to 450 lines (estimate).

- *Gain*: a part and its twin are 5,000 to 20,000 tokens (estimate) and are read together; the brief of a worker names a part; the list of programs (115 lines) and the help (19) can stand once.
- *Cost*: the start from the web and the renewal take `skill-refresher.sh` and `.ps1` from the root of `main`, so the joined files stay in git. Every change is then in git twice; `.gitattributes` with `-diff` for the two keeps reviews to the parts. Somebody will edit a joined file:
  a check has to join anew and compare. A line number in an error is that of the joined file.
- *The tests* need no change: they read the joined files, replace the constants there and check the names there.
- *How*: plain joining in a fixed order, nothing else. No templates, no shortening, no comments taken out: what runs on people's computers has to be what was reviewed.
- *What it does not do*: a part of the sh script still shares every variable with all others. Parts without steps 2 and 3 would look tidier than they are.

If only one of them is done, let it be the lines: at most some 160 letters, one statement each where there is an `if`. The scripts would get about a tenth longer (estimate), and easier.

## 4. The two languages

**Hardly drifted.** Of the 38 commits of `main..feb0b1b` that touch the scripts 36 touch both; the others are 1 and 22 lines. 193 pairs of functions can be matched by their comments and texts alone, 181 of them in the same order. They hold 2,157 lines in sh and 2,378 in ps1. Of the pairs nine differ by 8 lines or more, most
because the language wants it (`Invoke-Git`, `Get-Hashes`); `survey` / `Test-Targets` (55 / 76) is the one worth a look. Two differences in behaviour are named in part 1. A third is harmless: ps1 takes a file with a zero byte as binary when it looks past line ends, sh does not.

**Double work that can be taken away**

- *Texts*: 187 of 216 are the same. A test that takes the texts out of both and compares them, with a list of those that differ on purpose, costs some 30 lines (estimate) and ends the comparing by eye. Do not put them into a shared file: they are full of variables, and code without its words is harder to read.
- *Comments*: 191 of 470 longer ones stand word for word in both, 357 share most of their words. They are a fifth of each file. Let a rule's reason stand once, in `docs/folders.md` or `docs/choice.md`, and in the code its name. The project's own rule asks for that already. Gain: 300 to 400 places less to keep in step (estimate).
- *The list of programs and the help*: once, if there are parts; until then the test on the lists is enough.
- *Behaviour*: `tests/paths.py --compare` holds two systems against each other. The two differences above came through because nobody makes a host fail in the middle of `author_ever`, or keeps a lock for 15 s. A scenario for each belongs into `tests/test.py`.
- *Leave*: no generator, no common language for both. The hard places are just those where the languages differ.

**The twin is the better model for the structure.** ps1 hands records around (`$c` in `Find-Base`, objects in lists); sh does the same with 15 globals and files. Where the two are to be alike, let sh come nearer to ps1: one file for each record, one function that takes a row out.

## 5. What to do, in which order

| | Step | Gain | Cost and risk | What would show a fault |
|---|---|---|---|---|
| 1 | **The developer decides** on the table: keep the last one that gave way (L, K, I)? and H, M, N | up to 133 / 149 lines for K and I, some 50 each for H and N; makes the steps 4 to 6 smaller | a promise less, or a folder more on the disk | the chains of `lies`, `sources`, `broken-*`; their expectations change with the promise, so each changed one is read by a person |
| 2 | **Guards.** Clear `all_read`; one rule for `remove` without the lock; delete `judging`; in `tests/names.py`: a variable that only one function sets is not read there before it is set; the test on the texts | two faults; a whole kind of fault cannot come back | small: some 50 lines of tests | the two new scenarios; `both_scripts` |
| 3 | **One form in sh.** "No answer" is 2 everywhere, "no" is 1; a helper pair for rows about a folder (`without FOLDER LIST`, `mark WORD FOLDER LIST`); reasons get a code beside the text; long lines broken | 30 places of awk become one; about 60 lines (estimate); the most important rule can be seen in the code | 22 functions and all who call them: dull work with one danger, a caller that is overlooked. Do it function by function | `tests/test.py` where hosts refuse; for each function that changes a search for all its callers |
| 4 | **One way to find** (`one-way-to-find`): one ranking, one likeness, one store of the history; `name_new` and `find_given` over it; one loop for `add_all` and `many_on` | 80 to 120 lines a script (estimate); three places become one | behaviour changes where they disagree today: equally good folders. Decide first: none is taken | the scenarios on moved skills, addresses and `add-all`; the chains of `author` and `several` |
| 5 | **Replace by rename.** A folder that gives way, or is new, is built whole beside its place; then the old one is renamed away and the new one in; then the old one goes, or is kept (step 1). Ordinary updates stay file by file, for the person's files lie there | most of `bring_back`, `overtaken`, `came` and half of `put_back`: 40 to 60 lines a script (estimate); one of the `loose-ends` (the empty folder) | Windows may refuse to rename a new folder that a scanner reads: try again for some seconds. New files of a clone still have to come over. Two hidden names beside the skill instead of one | `broken-*` at every place, with `-git`; `--random` with new seeds; Windows as well |
| 6 | **Split `turn_on` and `survey`**: agree (what is wanted, what is there), fetch (all that needs the network), do (from `hold` to `release`), tell. One record for each folder in the state in place of `dir`, `base`, `own`, `yes`, `way` | no lines; the next change to `install` is made in one of four places | the format of the state changes: easy before the release, dear after it, so not later than that | the whole of `test.py` and `paths.py`; `real.py` for the keys of the state |
| 7 | **Sources in parts**, joined by one step, with its check | reading and comparing at a quarter of the cost (estimate); list and help once | every change in git twice; one more rule | the check "joined anew it is the same"; the first start from the web after the push |

**What makes what needless.** If the last one that gave way is kept (1), K and I go and step 5 gets simpler, because the old folder is always there to be put back. If L goes altogether, step 5 is needless but for new folders. Step 4 before 7, or the three rankings are carried into three parts. Step 6 is
worth its risk only if the state changes anyway; without it leave `turn_on` as it is: long, but in the right order, and its order is what protects the user.

**Before the release** I would do 1, 2, 3 and 5, and the state's format of 6. Steps 4 and 7 lose nothing by waiting, except that every change until then is dearer.

**What I have not looked at closely**: in the twin the lines ps 360 to 1253, 1953 to 2226, 2488 to 2721 and 2871 to 3505 were compared by script and by samples, not read; no test was run and no host asked. `none_fits` was passed over.
