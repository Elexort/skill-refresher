# A second look at table.md

All 643 rows (739 chains, the groups add up) were read against `README.md` and the owner's decisions; only then `findings.md`. The program was not read. Of `tests/paths_folders.py` I read only how the cells of the rows with a break are made, after the list was finished, because two outcomes could not be understood otherwise.

"Known" means: in `findings.md`, with its number. The worst come first. The table is of 12a103c; what was mended later is not visible in it.

## Groups

**1. After a break: half one skill, half the other. One row of it is judged "yes".**
- Rows 601, 604, 605 (Broken off, and the person comes before the program; the same under git); 620, 623, 625 (Broken off, and then a command); 627 (the same under git).
- 601 and 605: the person puts a skill of their own there after the break, and the end is "version 2 and ['key.txt', 'my.sh']": their SKILL.md is gone. 620, 623, 625, 627: "no version of either skill".
- **604 is the same thing with a clone of the person's**, and is judged "yes": "shared: version 2 and ['gone/b1.txt', 'key.txt', 'mine.txt', 'scripts/x.sh']". `gone/b1.txt` and `scripts/x.sh` are of the other source, SKILL.md is of version 2: our version was written into the person's clone, which had an unpushed commit.
- Expected: README, "If that is broken off and you put another skill there meanwhile, that one is not touched either"; "A skill is never left half updated"; the decision that a clone with commits of its own is left alone.
- How bad: loss (601, 605), broken promise (the others). In 604 the commit itself is probably still in `.git`; the files in the folder were changed all the same.
- Known: 35 and 37, for all but 604. **Number 35 says the opposite of row 604:** "What holds: a clone put there with a commit of the person's is left alone at every place". One of the two is wrong. Sure of the contradiction; whether 4e4c94f mends 604 too should be tried by itself.

**2. Two breaks, and the folder is gone. Judged "yes".**
- Row 635 (Broken off, and then turned off): `add ADDRESS` broken off, `remove` broken off, a day passes; another skill with a file of the person's had been there. The list of outcomes begins with an empty one: "** ** **or** shared: version 1 of the other source … **or** shared: version 2".
- The empty outcome means that nothing at all lies in any folder (the script leaves out places with nothing in them). The former skill, `login.txt` and the new skill are all not there, and as the skill is off by then, no later start puts it right.
- Expected: the decision "after a break the next start finishes what was begun"; README, "Nothing breaks"; and `remove` says "The skill itself stays where it is".
- How bad: loss for whoever does not know where to look. Row 634 (`install` instead of the day) ends well at all 14 places, so the old folder is probably still there under a hidden name.
- Known: the last point of 18 describes just this. But the head of `findings.md` says that 17 to 20 are put right on 12a103c, the commit of this table. Fairly sure that this point is not.

**3. The author's repository is gone and a stranger has taken its name: no warning, and in an ordinary folder no wait.**
- Rows 371, 372, 374, 376 (What the author does), `add ADDRESS` once more: "brought the stranger's" at once. The answer: "demo is kept up to date from GitHub: maker/skills. The latest version is installed. / Until now it was kept up to date from GitHub: maker/skills, folder skills/demo." The same name twice; nobody can see from it that this is another repository.
- Rows 373, 375, 377, 415, 417, the same with a clone: "A new version waits until DATE". So the same event brings a stranger's files at once into an ordinary folder and after two days into a clone. No reason is to be seen.
- Rows 367 to 370, `add NAME`: "there is no public repository maker/skills on github.com". There is one, the stranger's. Leaving the skill alone is right, the reason is untrue; a person or agent who opens the page will take the program for broken, and will then give the address (371).
- Expected: README, "With protection … A new version is installed after 2 days"; the decision that only a skill that is not on yet gets the latest at once (this one is on, and the address is the same). "The address is the truth" covers that the stranger's comes, not that nothing is said.
- How bad: misleading, and the very case that the wait is for. README's sentence on another source ("the latest version from there goes into all") can be read as allowing "at once".
- Known: 23 knows the wrong command for going back, now left out; 32 knows the mixture in 414 and 416. The missing warning, the two different waits and 367 to 370 are not known.

**4. A copy with one line added is "this skill" for one command and "another skill" for the next.**
- Row 75 (Whatever lies there, not under git), `install --all`, in Codex the skill with a line of the person's in SKILL.md: "Left alone: ~/.codex/skills/demo, another skill of the same name or one changed by hand." It stays at version 1. In rows 42 to 45 `install` (Codex) updates the same copy and names SKILL.md. In row 76 a *wholly different* skill in the same place is deleted. So `--all` removes a stranger's skill from Codex but leaves the outdated copy of this one, which Codex goes on reading.
- Row 91, `add NAME`, then `add` of another source: Claude Code has the skill with a line added and `login.txt`, `notes/mine.txt`. Everything goes, the two files are not named. With an unedited copy (row 90) they stay and are named. Row 109 shows that `add NAME` had not updated that copy; 103 shows that `add ADDRESS` does.
- Expected: README, "A copy counts as this skill if more than half of the `SKILL.md` of any version is in yours"; "`install` replaces every file of the skill that is not as the author has it"; "`--all`: every program found"; "so updates never stop".
- How bad: 75 broken promise. 91 loss of files; the answer names the folder, and the rule for "another skill" allows it, but by README this copy is not another skill. Sure of 75, fairly sure of 91.
- Known: no (19 was about the same mistake in `add ADDRESS` and `install`).

**5. `install --all` treats Codex otherwise than `install` (Codex), and says nothing.**
- Row 201 (under git): a clone of a fork in Codex stays with its commit. The answer is only "Done. demo is installed: Universal, Claude Code." Row 161, `install` (Codex): the clone goes over to the author's version and the answer says so. Row 184: `status` calls the same state "not finished". An agent that reads 201 believes all is done.
- Row 79 (not under git): a link in Codex to `~/Documents/demo`: the files *behind* the link are updated without a word. Row 49, `install` (Codex): the link is replaced, "~/Documents/demo, which stays as it is". README: "what it leads to is not touched" (said there of another skill).
- Rows 73, 74, 79, 197, 199, 202: Codex' own copy was updated, but the answer names only "Universal, Claude Code".
- Expected: `--all` "means all of them"; README, "With the address of the skill's page the folder leaves such commits for the author's version".
- How bad: 201 broken promise and silent; 79 surprise; the last small. Known: no.

**6. An untrue "and the version comes", and advice that leads nowhere.**
- Row 178 (`add NAME`, another skill's clone in Claude Code, in a merge): "finish it or break it off, and the version comes". It will not: `add NAME` never replaces another skill, and row 176 shows the same clone without a merge: "Left alone … another skill of the same name".
- Rows 241 and 276: the same sentence, and in the next line "Nothing was changed". Nothing was turned on for this folder, so nothing comes until the command is given again. That is what should be said.
- Rows 177, 180: "changes in this folder that are not pushed … push them or take them back" about a stranger's clone or the person's own repository, where the person has nothing to do at all.
- Rows 150, 151, 177, 191, 220, 240, 250, 259, 275: the same words for a stash or a commit that only a tag has. `git status` is clean then; the person cannot find what is meant.
- How bad: misleading. Sure of 178, 241, 276. In 152, 192, 221 it may be true; the table does not show the day after.
- Known: 12 knows this kind of sentence elsewhere; these rows no.

**7. A clone of the very skill is given up for good because git was missing once.**
- Row 559 (What keeps it from its work): git is gone, `install` (shared, Claude Code), git is back, a day passes. The clone stays at version 1: "Left alone: ~/.agents/skills/demo, another skill of the same name or one changed by hand." It is this skill, unedited, and the person had chosen that folder. After a full disk or a locked folder (rows 480, 570) the same chain is finished the next day; row 564 goes on when git is back.
- How bad: broken promise, and the reason is untrue. What `install` had said at the time is not in the table. Known: no.

**8. Pushed commits: said in one case, not in the other.**
- Rows 141, 186, 249, 255 (under git): a clone of *another* repository with a pushed commit of the person's is deleted. The answer: "In its place was the skill from GitHub: other/demo. To take that back …". That command does not bring the commit back. Rows 161, 164, 231, 253, 261 (clones that stay) do say "had commits that are not in main … They are only where they are pushed to now".
- How bad: misleading; nothing is lost. The sentence is missing where the whole clone goes. Known: no.

**9. "Another skill of the same name, or one changed by hand" said of what is neither.**
- Rows 53, 54, 98, 113, 122: the link led to this very skill, unedited. Row 96: the copy had just been kept up to date by the program itself, and the same answer says so two sentences before.
- Row 112: also for a link that leads nowhere: "was only a link to ~/Documents/demo, which stays as it is … What was there before was another skill". There was neither a folder nor a skill.
- Row 16: "none of the copies of demo is from GitHub: maker/skills". It is from there; it is left out because it is a link, as the line before says.
- Rows 37, 72: "where somebody develops the skill", of another skill.
- How bad: small, but it frightens: people think that something of their own was replaced. Known: 32 knows the sentence in another case only.

**10. A program that was asked for gets nothing of its own, and the answer is silent about what lies there.**
- Rows 47, 48, 51, 52, 77, 78, 81: in Codex a folder without SKILL.md, a file or a dead link stays; not a word. Rows 84, 85, 88, 89, 94, 95, 105, 106 say "is there, but has no SKILL.md: left alone". Row 93 (empty folder) is silent, 94 is not.
- Expected: README, "Not touched, and you are told: … a folder without a `SKILL.md` of its own". The skill does reach Codex through the shared folder, so the harm is small.
- How bad: broken promise, small. Known: no.

**11. "demo is in no folder of a known program", though it is; and `add-all` that says nothing at all.**
- Rows 12, 13, 57, 58: a folder without SKILL.md (or a file) of that name is there. The answer denies it and offers `install …`, which then leaves this very folder alone (rows 88, 89).
- Rows 17, 23, 24, 27: `add-all` with nothing to turn on answers with nothing. An agent cannot tell this from a failure. Row 23 also passes over a folder without SKILL.md, though README says "If one cannot be turned on, it says why" (whether that is "a skill found" can be argued).
- How bad: misleading, small. Known: no.

**12. Files that stay are named in one answer and not in the next.**
- Not named: rows 19, 41, 74 (ordinary folder), 124, 125, 167, 246, 256 (clone replaced, files stay), 234. Named: 42, 45, 83, 90, 103, 126, 204, 207, 213. In 41 and 42 the same `login.txt` stays; it is named only if SKILL.md was edited too.
- Expected: README, "anything else that the version does not have stays, and is named once in the answer".
- How bad: broken promise on paper, harmless. Either the sentence or the answers should change. Known: no.

**13. A skill that has moved is not found when it is turned on for the first time.**
- Rows 404 to 408 (What the author does): the author only moves the folder; `add NAME` and `add ADDRESS` turn nothing on: "has moved it and it is not certain where". Row 386: when it is on already, the same move is followed.
- For a clone (405, 407, and 388, 390, 392, 394 after a removal): "the folder of the repository … has no SKILL.md, so it is no skill". For an ordinary folder: "its author has removed it, or has moved it". The clone's owner is not told what has happened.
- Expected: README, "it is usually found there". No answer says what to do: give the address of the new place.
- How bad: surprise; README leaves room. Known: no (26 is another case).

**14. Without network the wait begins anew.**
- Rows 532, 533, 535, 537 (What keeps it from its work): a version comes out, its days pass while there is no network; the network is back: "a new version waits until DATE". It has been public longer than the wait. A skill that is turned on on that day would get it at once.
- README: a version is installed "after 2 days"; "The count starts anew" only "if another version comes out meanwhile". A laptop used once in a while is always behind.
- How bad: surprise; may be meant so, then README should say it. Known: no.

**15. A refusal that does not say what to do, or gives a doubtful reason.**
- Rows 330, 332, 333 (What the person does): the person has put the skill of other/demo there by hand; `add NAME`: "none of the copies of demo is from GitHub: maker/skills. Nothing was changed." No next step. Without the old record the same skill is turned on from other/demo at once (row 20). `add` with the other address, or `remove` first, would help.
- Rows 130, 136 (under git), a clone of a fork: "GitHub did not answer, or there is no network", judged "yes". In this chain the network is there, and rows 168, 253 and others work. Row 136's answer begins with an empty part. Unsure whether the program or the stand-in is the cause; it should not count as "yes" before that is known.
- Row 139: a clone of a fork is left in the shared folder without a word; its neighbour 138 says "Left alone".
- How bad: misleading. Known: no.

**16. Small things.**
- 308 and one outcome of 602: a file that the person adds after the command and before it can be carried out goes with the old folder. By the rule; `status` then says only "up to date" (308). In the same time another *skill* put there is spared (306, 307).
- 586, 615, 619, 622: empty folders of the former skill stay (`data/`, `lib/`, `gone/`, `scripts/`). Not known (38 is another one).
- 235: the same command for going back stands twice in one answer.
- 511 to 514: "it has a link in it, more": nobody will see that `more` is the name of the link.
- 327: `add <address of its page>` although the program knows the address; 55 and 102 fill it in.
- 306 (known 36); 504, 571, 572, 574, 575, 577 to 579 (known 21); 619, 621, 626 (known 27); 603, 637, 638, 641, 642 (known 38): judged fairly. 621 and 626 are more than small for whoever had files in the folder: it is gone and nothing was said.

## In order

- **Whatever lies there, not under git:** all but groups 4, 5, 9 to 12. Persons' files stay or go as decided; other skills are not touched by `add NAME` and `add-all`.
- **Whatever lies there, under git:** all but groups 5, 6, 8, 9, 12, 15. No unpushed commit, stash, tag, merge or worktree is lost in any row.
- **From one source to another and back** (282 to 305): in order.
- **What the person does while the skill is on:** in order but for 330, 332, 333 and small things. The best answers of the table are here (315, 318).
- **What the author does:** in order but for groups 3 and 13. New versions, rewritten history, renaming, removal and return are right.
- **Several skills, and turning off** (426 to 471): in order.
- **What keeps it from its work:** in order but for groups 7 and 14.
- **Broken off, and then the next day**, also under git and beside edited files (584 to 597): in order but for empty folders (586).
- **Broken off, and the person comes first:** 598 to 600, 606 to 608 in order.
- **Broken off, and once more** (609 to 617): in order but for empty folders (615).
- **Broken off, and then a command:** 618, 622, 624, 628 in order. **And then turned off:** 629 to 634, 636, 639, 640, 643 in order.

## What I could not judge from the table alone

- **What was said after a break.** In the rows with "broken off before each of its changes" the column "What it said" is that of the run that was *not* broken off (the script takes it from there; the head of the table does not say so). Row 620 shows "The latest version is installed", while number 37 quotes another answer. So I judged no answer in rows 584 to 643 but by `findings.md`.
- **Which outcome belongs to which place.** In 601, 602, 604 and 605 "version 1 of the other source and ['login.txt']" looks as if the person's new skill had been thrown out for the old one. By the script it is the state right at the break: where nothing had been written down yet, the day after is left out. Harmless, but the table should say it.
- **What the earlier commands said.** Only the last answer is shown. After a full disk, no network, a refusing scheduler or missing files, some commands are carried out later (472 to 484, 489 to 492, 544, 570) and others forgotten (303 to 305, 493 to 499, 515 to 531, 538 to 543, 561, 562). Whether the person was told which, cannot be seen. It matters most in 472, 474, 478 and 502, where a folder with `login.txt` goes the next day and `status` says only "up to date" (number 28 says that the first answer now warns).
- Exit codes, times and what stands on the screen in between are not in the table. Windows was only sampled.
